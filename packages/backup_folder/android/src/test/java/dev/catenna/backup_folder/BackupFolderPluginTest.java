package dev.catenna.backup_folder;

import static org.junit.Assert.assertArrayEquals;
import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;
import static org.robolectric.Shadows.shadowOf;

import android.app.Activity;
import android.content.Intent;
import android.content.pm.ProviderInfo;
import android.database.Cursor;
import android.database.MatrixCursor;
import android.net.Uri;
import android.os.CancellationSignal;
import android.os.Looper;
import android.os.ParcelFileDescriptor;
import android.provider.DocumentsContract;
import android.provider.DocumentsContract.Document;
import android.provider.DocumentsProvider;

import org.junit.Before;
import org.junit.Rule;
import org.junit.Test;
import org.junit.rules.TemporaryFolder;
import org.junit.runner.RunWith;
import org.robolectric.Robolectric;
import org.robolectric.RobolectricTestRunner;
import org.robolectric.annotation.Config;

import java.io.File;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.io.RandomAccessFile;
import java.lang.reflect.Proxy;
import java.nio.file.Files;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

/** Файлы плагина над источником документов, который ведёт себя как системный: «w» не обрезает, запись может сорваться. */
@RunWith(RobolectricTestRunner.class)
@Config(sdk = {31, 34})
public class BackupFolderPluginTest {
    private static final String AUTHORITY = "dev.catenna.test.documents";

    @Rule
    public final TemporaryFolder folder = new TemporaryFolder();

    private Activity activity;
    private BackupFolderPlugin plugin;

    @Before
    public void setUp() {
        Docs.root = folder.getRoot();
        Docs.failWrites = 0;
        ProviderInfo info = new ProviderInfo();
        info.authority = AUTHORITY;
        info.exported = true;
        info.grantUriPermissions = true;
        info.readPermission = info.writePermission = android.Manifest.permission.MANAGE_DOCUMENTS;
        Robolectric.buildContentProvider(Docs.class).create(info);
        activity = Robolectric.buildActivity(Activity.class).create().get();
        plugin = newPlugin();
    }

    private BackupFolderPlugin newPlugin() {
        BackupFolderPlugin p = new BackupFolderPlugin();
        BinaryMessenger messenger = fake(BinaryMessenger.class);
        p.onAttachedToEngine(new FlutterPlugin.FlutterPluginBinding(activity.getApplicationContext(), null, messenger, null, null, null, null));
        p.onAttachedToActivity(fake(ActivityPluginBinding.class));
        return p;
    }

    @SuppressWarnings("unchecked")
    private <T> T fake(Class<T> type) {
        return (T) Proxy.newProxyInstance(type.getClassLoader(), new Class<?>[]{type}, (self, method, args) -> method.getName().equals("getActivity") ? activity : null);
    }

    // ---------- «Сохранить как» ----------

    @Test
    public void saveAs_overLongerFile_leavesNoTail() throws Exception {
        File file = file("copy.catenna", "прежняя, более длинная копия");
        assertEquals(true, saveAs(file, "новая").get());
        assertEquals("новая", text(file));
    }

    @Test
    public void saveAs_failedWrite_keepsWhatWasThereAndDropsNewFile() throws Exception {
        File old = file("old.catenna", "прежняя копия");
        Docs.failWrites = 1; // файл уже обрезан, а запись сорвалась
        assertEquals("io", saveAs(old, "новая").errorCode());
        assertEquals("прежняя копия", text(old));

        File created = file("new.catenna", ""); // так файл создаёт сам системный диалог
        Docs.failWrites = 1;
        assertEquals("io", saveAs(created, "новая").errorCode());
        assertFalse(created.exists());
    }

    @Test
    public void saveAs_cancelled_andBusy() {
        Answer first = call(plugin, "saveAs", saveArgs("x"));
        assertEquals("busy", call(plugin, "saveAs", saveArgs("x")).errorCode());
        plugin.onActivityResult(startedRequest(), Activity.RESULT_CANCELED, null);
        assertEquals(false, first.get());
    }

    @Test
    public void saveAs_processDiedWhileDialogWasOpen_removesOnlyEmptyFile() throws Exception {
        call(plugin, "saveAs", saveArgs("x"));
        int request = startedRequest();
        File empty = file("new.catenna", "");
        File full = file("old.catenna", "прежняя копия");
        BackupFolderPlugin restarted = newPlugin(); // новый процесс не помнит, что собирались записать
        assertTrue(restarted.onActivityResult(request, Activity.RESULT_OK, new Intent().setData(uri(empty))));
        assertTrue(restarted.onActivityResult(request, Activity.RESULT_OK, new Intent().setData(uri(full))));
        call(restarted, "listFiles", args("folder", tree())).get(); // тот же поток: предыдущее уже выполнено
        assertFalse(empty.exists());
        assertEquals("прежняя копия", text(full));
    }

    // ---------- чтение файла ----------

    @Test
    public void openFile_readsWithinLimitOnly() throws Exception {
        File file = file("statement.csv", "12345");
        Map<?, ?> read = (Map<?, ?>) openFile(file, 5).get();
        assertEquals("statement.csv", read.get("name"));
        assertArrayEquals("12345".getBytes("UTF-8"), (byte[]) read.get("bytes"));
        assertEquals("too_large", openFile(file, 4).errorCode());
        assertTrue(file.delete());
        assertEquals("io", openFile(file, 5).errorCode());
    }

    // ---------- папка копий ----------

    @Test
    public void folder_writeListDelete() throws Exception {
        String id = (String) call(plugin, "writeFile", writeArgs("a.catenna", "копия")).get();
        assertEquals("копия", text(new File(folder.getRoot(), "a.catenna")));
        List<?> files = (List<?>) call(plugin, "listFiles", args("folder", tree())).get();
        assertEquals("a.catenna", ((Map<?, ?>) files.get(0)).get("name"));
        assertNull(call(plugin, "deleteFile", args("folder", tree(), "id", id)).get());
        assertEquals(0, folder.getRoot().list().length);
    }

    @Test
    public void folder_failedWriteLeavesNoFile() {
        Docs.failWrites = 1;
        Answer answer = call(plugin, "writeFile", writeArgs("a.catenna", "копия"));
        assertEquals("io", answer.errorCode());
        assertFalse("путь к папке человека не должен попасть в журнал", String.valueOf(answer.message).contains("a.catenna"));
        assertEquals(0, folder.getRoot().list().length);
    }

    // ---------- вспомогательное ----------

    private Answer saveAs(File file, String text) {
        Answer answer = call(plugin, "saveAs", saveArgs(text));
        plugin.onActivityResult(startedRequest(), Activity.RESULT_OK, new Intent().setData(uri(file)));
        return answer;
    }

    private Answer openFile(File file, int maxBytes) {
        Answer answer = call(plugin, "openFile", args("maxBytes", maxBytes));
        plugin.onActivityResult(startedRequest(), Activity.RESULT_OK, new Intent().setData(uri(file)));
        return answer;
    }

    private int startedRequest() {
        return shadowOf(activity).getNextStartedActivityForResult().requestCode;
    }

    private static Answer call(BackupFolderPlugin plugin, String method, Map<String, Object> args) {
        Answer answer = new Answer();
        plugin.onMethodCall(new MethodCall(method, args), answer);
        return answer;
    }

    private static Map<String, Object> args(Object... pairs) {
        Map<String, Object> m = new HashMap<>();
        for (int i = 0; i < pairs.length; i += 2) m.put((String) pairs[i], pairs[i + 1]);
        return m;
    }

    private static Map<String, Object> saveArgs(String text) {
        return args("name", "copy.catenna", "bytes", bytes(text), "mime", "application/octet-stream");
    }

    private static Map<String, Object> writeArgs(String name, String text) {
        return args("folder", tree(), "name", name, "bytes", bytes(text), "mime", "application/octet-stream");
    }

    private static byte[] bytes(String text) {
        return text.getBytes(java.nio.charset.StandardCharsets.UTF_8);
    }

    private File file(String name, String text) throws IOException {
        File f = new File(folder.getRoot(), name);
        Files.write(f.toPath(), bytes(text));
        return f;
    }

    private static String text(File file) throws IOException {
        return new String(Files.readAllBytes(file.toPath()), java.nio.charset.StandardCharsets.UTF_8);
    }

    private static Uri uri(File file) {
        return DocumentsContract.buildDocumentUri(AUTHORITY, file.getName());
    }

    private static String tree() {
        return DocumentsContract.buildTreeDocumentUri(AUTHORITY, Docs.ROOT).toString();
    }

    /** Ответ канала: приходит из фонового потока через главный. */
    private static final class Answer implements MethodChannel.Result {
        private boolean done;
        private Object value;
        private String error;
        String message;

        @Override
        public void success(Object result) {
            assertFalse("канал ответил дважды", done);
            done = true;
            value = result;
        }

        @Override
        public void error(String code, String message, Object details) {
            assertFalse("канал ответил дважды", done);
            done = true;
            error = code;
            this.message = message;
        }

        @Override
        public void notImplemented() {
            throw new AssertionError("метод не поддержан");
        }

        private void await() {
            long until = System.nanoTime() + 10_000_000_000L;
            while (!done && System.nanoTime() < until) {
                shadowOf(Looper.getMainLooper()).idle();
                Thread.yield();
            }
            assertTrue("нет ответа", done);
        }

        Object get() {
            await();
            assertNull(message, error);
            return value;
        }

        String errorCode() {
            await();
            return error;
        }
    }

    /** Источник документов над папкой. */
    public static final class Docs extends DocumentsProvider {
        static final String ROOT = "root";
        static File root;
        static int failWrites;

        private static File of(String id) {
            return id.equals(ROOT) ? root : new File(root, id);
        }

        private static Cursor rows(String[] projection, File... files) {
            MatrixCursor c = new MatrixCursor(projection == null ? new String[]{Document.COLUMN_DOCUMENT_ID, Document.COLUMN_DISPLAY_NAME} : projection);
            for (File f : files) {
                c.newRow().add(Document.COLUMN_DOCUMENT_ID, f.equals(root) ? ROOT : f.getName()).add(Document.COLUMN_DISPLAY_NAME, f.getName())
                        .add(Document.COLUMN_MIME_TYPE, f.isDirectory() ? Document.MIME_TYPE_DIR : "application/octet-stream")
                        .add(Document.COLUMN_SIZE, f.length()).add(Document.COLUMN_LAST_MODIFIED, f.lastModified());
            }
            return c;
        }

        @Override
        public boolean onCreate() {
            return true;
        }

        @Override
        public Cursor queryRoots(String[] projection) {
            return new MatrixCursor(new String[0]);
        }

        @Override
        public Cursor queryDocument(String id, String[] projection) throws FileNotFoundException {
            if (!of(id).exists()) throw new FileNotFoundException(id);
            return rows(projection, of(id));
        }

        @Override
        public Cursor queryChildDocuments(String parent, String[] projection, String order) {
            return rows(projection, root.listFiles());
        }

        @Override
        public boolean isChildDocument(String parent, String id) {
            return true;
        }

        @Override
        public String createDocument(String parent, String mime, String name) throws FileNotFoundException {
            try {
                assertTrue(of(name).createNewFile());
            } catch (IOException e) {
                throw new FileNotFoundException(name);
            }
            return name;
        }

        @Override
        public void deleteDocument(String id) {
            assertTrue(of(id).delete());
        }

        @Override
        public ParcelFileDescriptor openDocument(String id, String mode, CancellationSignal signal) throws FileNotFoundException {
            if (mode.contains("w") && failWrites > 0) {
                failWrites--;
                try (RandomAccessFile f = new RandomAccessFile(of(id), "rw")) {
                    f.setLength(0);
                } catch (IOException e) {
                    throw new FileNotFoundException(id);
                }
                return ParcelFileDescriptor.open(of(id), ParcelFileDescriptor.MODE_READ_ONLY); // запись в него сорвётся
            }
            return ParcelFileDescriptor.open(of(id), ParcelFileDescriptor.parseMode(mode));
        }
    }
}
