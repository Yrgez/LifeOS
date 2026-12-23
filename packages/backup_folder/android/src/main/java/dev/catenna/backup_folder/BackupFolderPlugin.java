package dev.catenna.backup_folder;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.Intent;
import android.content.UriPermission;
import android.database.Cursor;
import android.net.Uri;
import android.os.Handler;
import android.os.Looper;
import android.provider.DocumentsContract;
import android.provider.OpenableColumns;
import android.system.ErrnoException;
import android.system.OsConstants;

import androidx.annotation.NonNull;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.PluginRegistry;

/**
 * Папка для резервных копий через Storage Access Framework: выбор папки с постоянным доступом (и отказ от него),
 * запись, перечисление и удаление файлов только в ней. Здесь же — «Сохранить как» и выбор одного файла для чтения
 * (выписка, копия): он читается прямо из источника и нигде не сохраняется. Файловые операции — не в главном потоке.
 */
public class BackupFolderPlugin implements FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware,
        PluginRegistry.ActivityResultListener {
    private static final int PICK_FOLDER = 0x4C05;
    private static final int SAVE_AS = 0x4C07;
    private static final int OPEN_FILE = 0x4C09;
    /** Прежнее содержимое файла держится в памяти до конца записи только такого размера (копия за десятилетия — единицы мегабайт). */
    private static final int KEPT_BYTES = 16 * 1024 * 1024;

    private MethodChannel channel;
    private Context context;
    private ActivityPluginBinding activityBinding;
    private MethodChannel.Result pendingPick;
    private MethodChannel.Result pendingSave;
    private byte[] pendingSaveBytes;
    private MethodChannel.Result pendingOpen;
    private int pendingOpenMax;
    private final ExecutorService io = Executors.newSingleThreadExecutor();
    private final Handler main = new Handler(Looper.getMainLooper());

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        context = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), "catenna/backup_folder");
        channel.setMethodCallHandler(this);
        io.execute(this::deleteOldFileCopies);
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        channel = null;
    }

    @Override
    public void onAttachedToActivity(@NonNull ActivityPluginBinding binding) {
        activityBinding = binding;
        binding.addActivityResultListener(this);
    }

    @Override
    public void onDetachedFromActivityForConfigChanges() {
        onDetachedFromActivity();
    }

    @Override
    public void onReattachedToActivityForConfigChanges(@NonNull ActivityPluginBinding binding) {
        onAttachedToActivity(binding);
    }

    @Override
    public void onDetachedFromActivity() {
        if (activityBinding != null) activityBinding.removeActivityResultListener(this);
        activityBinding = null;
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        switch (call.method) {
            case "pickFolder":
                pickFolder(result);
                return;
            case "saveAs":
                saveAs(result, (String) call.argument("name"), (byte[]) call.argument("bytes"), (String) call.argument("mime"));
                return;
            case "openFile":
                openFile(result, (Integer) call.argument("maxBytes"));
                return;
            case "hasAccess":
                result.success(hasAccess(Uri.parse((String) call.argument("folder"))));
                return;
            case "releaseFolder":
                releaseFolder(Uri.parse((String) call.argument("folder")));
                result.success(null);
                return;
            case "folderName":
                background(result, () -> folderName(Uri.parse((String) call.argument("folder"))));
                return;
            case "writeFile":
                background(result, () -> writeFile(Uri.parse((String) call.argument("folder")),
                        (String) call.argument("name"), (byte[]) call.argument("bytes"), (String) call.argument("mime")));
                return;
            case "listFiles":
                background(result, () -> listFiles(Uri.parse((String) call.argument("folder"))));
                return;
            case "deleteFile":
                background(result, () -> {
                    Uri tree = Uri.parse((String) call.argument("folder"));
                    Uri doc = DocumentsContract.buildDocumentUriUsingTree(tree, (String) call.argument("id"));
                    DocumentsContract.deleteDocument(context.getContentResolver(), doc);
                    return null;
                });
                return;
            default:
                result.notImplemented();
        }
    }

    private interface Work {
        Object run() throws Exception;
    }

    private void background(MethodChannel.Result result, Work work) {
        io.execute(() -> {
            try {
                Object value = work.run();
                main.post(() -> result.success(value));
            } catch (TooLargeException | OutOfMemoryError e) {
                main.post(() -> result.error("too_large", "File is too large", null));
            } catch (Exception e) {
                main.post(() -> result.error("io", describe(e), null));
            }
        });
    }

    private void pickFolder(MethodChannel.Result result) {
        Activity activity = activityBinding == null ? null : activityBinding.getActivity();
        if (activity == null) {
            result.error("no_activity", "No active screen to pick a folder", null);
            return;
        }
        if (pendingPick != null) {
            result.error("busy", "Folder picker is already open", null);
            return;
        }
        pendingPick = result;
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE);
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                | Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION);
        try {
            activity.startActivityForResult(intent, PICK_FOLDER);
        } catch (ActivityNotFoundException e) {
            pendingPick = null; // иначе следующий выбор навсегда отвечал бы «уже открыто»
            result.error("no_picker", "No system folder picker", null);
        }
    }

    /** «Сохранить как»: системный диалог создания файла — человек сам выбирает место и имя. */
    private void saveAs(MethodChannel.Result result, String name, byte[] bytes, String mime) {
        Activity activity = activityBinding == null ? null : activityBinding.getActivity();
        if (activity == null) {
            result.error("no_activity", "No active screen to save a file", null);
            return;
        }
        if (pendingSave != null) {
            result.error("busy", "File save dialog is already open", null);
            return;
        }
        pendingSave = result;
        pendingSaveBytes = bytes;
        Intent intent = new Intent(Intent.ACTION_CREATE_DOCUMENT);
        intent.addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType(mime == null ? "application/octet-stream" : mime);
        intent.putExtra(Intent.EXTRA_TITLE, name);
        try {
            activity.startActivityForResult(intent, SAVE_AS);
        } catch (ActivityNotFoundException e) {
            pendingSave = null;
            pendingSaveBytes = null;
            result.error("no_picker", "No system save dialog", null);
        }
    }

    private boolean onSaveAsResult(int resultCode, Intent data) {
        MethodChannel.Result result = pendingSave;
        byte[] bytes = pendingSaveBytes;
        pendingSave = null;
        pendingSaveBytes = null;
        Uri doc = resultCode != Activity.RESULT_OK || data == null ? null : data.getData();
        if (result == null || bytes == null) {
            // система закрыла приложение, пока был открыт диалог: писать нечего, а созданный диалогом пустой файл выглядел бы копией
            if (doc != null) io.execute(() -> deleteIfEmpty(doc));
            return true;
        }
        if (doc == null) {
            result.success(false); // отменено
            return true;
        }
        background(result, () -> {
            byte[] was = readOrNull(doc, KEPT_BYTES);
            try {
                write(doc, bytes);
            } catch (Exception e) {
                // недописанный новый файл не оставляем; в прежний, который человек решил заменить, возвращаем его содержимое
                if (was != null && was.length == 0) {
                    delete(doc);
                } else if (was != null) {
                    try {
                        write(doc, was);
                    } catch (Exception ignored) {
                    }
                }
                throw e;
            }
            return true;
        });
        return true;
    }

    private void write(Uri doc, byte[] bytes) throws Exception {
        // «t» — обрезать: без него с Android 10 от более длинного прежнего файла остаётся хвост, и копия не открывается
        try (OutputStream out = context.getContentResolver().openOutputStream(doc, "wt")) {
            if (out == null) throw new FolderException("File is not writable");
            out.write(bytes);
            out.flush();
        }
    }

    /** null — файл не читается или больше предела. */
    private byte[] readOrNull(Uri doc, int maxBytes) {
        try {
            return read(doc, maxBytes);
        } catch (Exception | OutOfMemoryError e) {
            return null;
        }
    }

    private void deleteIfEmpty(Uri doc) {
        if (readOrNull(doc, 0) != null) delete(doc); // больше нуля байт не прочитать — значит, пуст
    }

    private void delete(Uri doc) {
        try {
            DocumentsContract.deleteDocument(context.getContentResolver(), doc);
        } catch (Exception ignored) {
        }
    }

    /** Выбор одного файла для чтения. Тип не ограничен: на части телефонов фильтр по типу прячет нужные CSV. */
    private void openFile(MethodChannel.Result result, int maxBytes) {
        Activity activity = activityBinding == null ? null : activityBinding.getActivity();
        if (activity == null) {
            result.error("no_activity", "No active screen to open a file", null);
            return;
        }
        if (pendingOpen != null) {
            result.error("busy", "File picker is already open", null);
            return;
        }
        pendingOpen = result;
        pendingOpenMax = maxBytes;
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        intent.addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType("*/*");
        try {
            activity.startActivityForResult(intent, OPEN_FILE);
        } catch (ActivityNotFoundException e) {
            pendingOpen = null;
            result.error("no_picker", "No system file picker", null);
        }
    }

    private boolean onOpenFileResult(int resultCode, Intent data) {
        MethodChannel.Result result = pendingOpen;
        int maxBytes = pendingOpenMax;
        pendingOpen = null;
        if (result == null) return true;
        if (resultCode != Activity.RESULT_OK || data == null || data.getData() == null) {
            result.success(null); // отменено
            return true;
        }
        Uri doc = data.getData();
        background(result, () -> readFile(doc, maxBytes));
        return true;
    }

    /** Имя и содержимое файла. */
    private Map<String, Object> readFile(Uri doc, int maxBytes) throws Exception {
        String name = null;
        try (Cursor c = context.getContentResolver().query(doc, new String[]{OpenableColumns.DISPLAY_NAME}, null, null)) {
            if (c != null && c.moveToFirst()) name = c.getString(0);
        }
        Map<String, Object> out = new HashMap<>();
        out.put("bytes", read(doc, maxBytes));
        out.put("name", name == null ? "" : name);
        return out;
    }

    /** Содержимое файла. Больше предела не читается: размер источник может и не назвать, поэтому считаются сами байты. */
    private byte[] read(Uri doc, int maxBytes) throws Exception {
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        try (InputStream in = context.getContentResolver().openInputStream(doc)) {
            if (in == null) throw new FolderException("File is not readable");
            byte[] chunk = new byte[64 * 1024];
            for (int n = in.read(chunk); n >= 0; n = in.read(chunk)) {
                if (n > maxBytes - bytes.size()) throw new TooLargeException();
                bytes.write(chunk, 0, n);
            }
        }
        return bytes.toByteArray();
    }

    /**
     * Прежние сборки выбирали файл плагином file_selector: он оставлял открытую копию выписки или резервной копии
     * в кэше приложения, в папке с именем-UUID третьей версии, и не удалял её. Больше таких папок никто не создаёт.
     */
    private void deleteOldFileCopies() {
        File[] dirs = context.getCacheDir().listFiles(f -> f.isDirectory()
                && f.getName().matches("[0-9a-f]{8}-[0-9a-f]{4}-3[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}"));
        if (dirs == null) return;
        for (File dir : dirs) {
            File[] files = dir.listFiles();
            if (files != null) for (File f : files) f.delete();
            dir.delete();
        }
    }

    @Override
    public boolean onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode == SAVE_AS) return onSaveAsResult(resultCode, data);
        if (requestCode == OPEN_FILE) return onOpenFileResult(resultCode, data);
        if (requestCode != PICK_FOLDER) return false;
        MethodChannel.Result result = pendingPick;
        pendingPick = null;
        if (result == null) return true;
        if (resultCode != Activity.RESULT_OK || data == null || data.getData() == null) {
            result.success(null);
            return true;
        }
        Uri tree = data.getData();
        try {
            context.getContentResolver().takePersistableUriPermission(tree,
                    Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_WRITE_URI_PERMISSION);
            result.success(tree.toString());
        } catch (Exception e) {
            result.error("permission", describe(e), null);
        }
        return true;
    }

    private boolean hasAccess(Uri tree) {
        for (UriPermission p : context.getContentResolver().getPersistedUriPermissions()) {
            if (p.getUri().equals(tree) && p.isWritePermission() && p.isReadPermission()) return true;
        }
        return false;
    }

    /** Отказ с нашим текстом — в нём нет ни пути, ни имени папки. */
    private static final class FolderException extends Exception {
        FolderException(String message) {
            super(message);
        }
    }

    /** Файл больше предела, названного приложением. */
    private static final class TooLargeException extends Exception {
    }

    /** Вид ошибки и код системы («IOException ENOSPC»), но не её текст: в нём бывает путь к папке, а он попал бы в журнал диагностики. */
    private static String describe(Exception e) {
        if (e instanceof FolderException) return e.getMessage();
        String kind = e.getClass().getSimpleName();
        return e.getCause() instanceof ErrnoException ? kind + " " + OsConstants.errnoName(((ErrnoException) e.getCause()).errno) : kind;
    }

    /** Отдаёт постоянный доступ к папке: приложение её забыло или выбрана другая. */
    private void releaseFolder(Uri tree) {
        try {
            context.getContentResolver().releasePersistableUriPermission(tree,
                    Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_WRITE_URI_PERMISSION);
        } catch (SecurityException ignored) {
            // доступа уже нет — его отозвали раньше
        }
    }

    private Uri folderDoc(Uri tree) {
        return DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree));
    }

    private String folderName(Uri tree) {
        String[] cols = {DocumentsContract.Document.COLUMN_DISPLAY_NAME};
        try (Cursor c = context.getContentResolver().query(folderDoc(tree), cols, null, null)) {
            if (c != null && c.moveToFirst()) return c.getString(0);
        }
        return null;
    }

    private String writeFile(Uri tree, String name, byte[] bytes, String mime) throws Exception {
        Uri doc = DocumentsContract.createDocument(context.getContentResolver(), folderDoc(tree), mime == null ? "application/octet-stream" : mime, name);
        if (doc == null) throw new FolderException("The folder refused to create the file");
        try {
            write(doc, bytes);
        } catch (Exception e) {
            delete(doc); // недописанный файл не оставляем — его нельзя было бы восстановить
            throw e;
        }
        return DocumentsContract.getDocumentId(doc);
    }

    private List<Map<String, Object>> listFiles(Uri tree) {
        Uri children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree));
        String[] cols = {
                DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                DocumentsContract.Document.COLUMN_DISPLAY_NAME,
                DocumentsContract.Document.COLUMN_LAST_MODIFIED,
                DocumentsContract.Document.COLUMN_SIZE,
                DocumentsContract.Document.COLUMN_MIME_TYPE,
        };
        List<Map<String, Object>> out = new ArrayList<>();
        try (Cursor c = context.getContentResolver().query(children, cols, null, null)) {
            while (c != null && c.moveToNext()) {
                if (DocumentsContract.Document.MIME_TYPE_DIR.equals(c.getString(4))) continue;
                Map<String, Object> m = new HashMap<>();
                m.put("id", c.getString(0));
                m.put("name", c.getString(1));
                m.put("modified", c.isNull(2) ? 0L : c.getLong(2));
                m.put("size", c.isNull(3) ? 0L : c.getLong(3));
                out.add(m);
            }
        }
        return out;
    }
}
