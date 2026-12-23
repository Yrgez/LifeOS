import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart' show compute;

/// Почему копию не удалось расшифровать. Текст для человека — в интерфейсе (по языку приложения),
/// здесь — причина и английское описание для журнала диагностики.
enum DecryptFailure { notBackup, otherVersion, badHeader, wrongPassword }

class BackupDecryptException implements Exception {
  final DecryptFailure reason;
  const BackupDecryptException(this.reason);

  String get message => switch (reason) {
        DecryptFailure.notBackup => 'not an encrypted Catenna backup',
        DecryptFailure.otherVersion => 'backup format or KDF version differs',
        DecryptFailure.badHeader => 'backup header is damaged',
        DecryptFailure.wrongPassword => 'authentication failed: wrong password or damaged backup',
      };

  @override
  String toString() => 'BackupDecryptException: $message';
}

/// Шифрование резервных копий паролем: PBKDF2-HMAC-SHA256 → AES-256-GCM.
/// Формат — JSON (удобно копировать в буфер обмена): параметры шифрования лежат рядом с данными,
/// а заголовок (формат, версия, число итераций) защищён как дополнительные аутентифицируемые данные.
class BackupCipher {
  const BackupCipher({this.iterations = defaultIterations, this.useIsolate = false});

  static const format = 'catenna-backup';
  static const version = 1;
  static const kdfName = 'pbkdf2-sha256';

  /// Рекомендация OWASP (2023) для PBKDF2-HMAC-SHA256. Чистый Dart: ≈ 2 с на настольном x86, на телефоне —
  /// несколько секунд в отдельном изоляте (время пишется в журнал диагностики). Значение хранится в самой копии:
  /// копии с прежними 150 000 итерациями читаются, менять можно без потери совместимости.
  static const defaultIterations = 600000;

  /// Меньше шифрование не принимает. Для нового пароля требования выше — [isStrongPassphrase]; здесь предел прежний,
  /// чтобы автокопия с заданным раньше паролем не остановилась.
  static const minPassphraseLength = 8;
  static const minNewPassphraseLength = 12;
  static const _maxAcceptedIterations = 2000000; // защита от «копий-ловушек» с огромной стоимостью разбора

  final int iterations;

  /// Выполнять тяжёлое вычисление ключа в отдельном изоляте (в приложении — да, чтобы не замирал интерфейс).
  final bool useIsolate;

  // То, что перебирают первым: частые слова, ряды клавиш, даты и другие числа подряд.
  static final _guessable = RegExp(r'\s|\d{4,}|passw[o0]rd|qwertyuiop|qwerty|asdfgh|zxcvbn|abcdef|letmein|iloveyou|welcome|admin|catenna|пароль|йцукен|фывапр|ячсмит');

  /// Годится ли пароль для новой копии. Файл копии можно унести и подбирать пароль без ограничения попыток: 8 цифр одна
  /// видеокарта перебирает часа за два даже при 600 000 итераций. Проверка отсекает заведомо слабое, но стойкости
  /// не обещает — надёжнее всего 4 случайных слова (совет стоит рядом с полем).
  static bool isStrongPassphrase(String p) =>
      p.length >= minNewPassphraseLength && p.toLowerCase().replaceAll(_guessable, '').split('').toSet().length >= 5;

  /// Это зашифрованная копия (а не обычный JSON)?
  static bool looksEncrypted(String text) {
    try {
      final j = jsonDecode(text);
      return j is Map && j['format'] == format;
    } catch (_) {
      return false;
    }
  }

  Future<String> encrypt(String plain, String passphrase) {
    if (passphrase.length < minPassphraseLength) {
      throw ArgumentError('passphrase shorter than $minPassphraseLength characters');
    }
    return useIsolate ? compute(_encryptJob, <Object>[plain, passphrase, iterations]) : _encryptCore(plain, passphrase, iterations);
  }

  Future<String> decrypt(String text, String passphrase) {
    return useIsolate ? compute(_decryptJob, <Object>[text, passphrase]) : _decryptCore(text, passphrase);
  }

  // ---------------- ядро ----------------

  static List<int> _randomBytes(int n) {
    final r = Random.secure();
    return List<int>.generate(n, (_) => r.nextInt(256));
  }

  static List<int> _aad(int iterations) => utf8.encode('$format|$version|$kdfName|$iterations');

  static Future<SecretKey> _derive(String passphrase, List<int> salt, int iterations) {
    return Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: iterations, bits: 256).deriveKeyFromPassword(password: passphrase, nonce: salt);
  }

  static Future<String> _encryptCore(String plain, String passphrase, int iterations) async {
    final salt = _randomBytes(16);
    final nonce = _randomBytes(12);
    final key = await _derive(passphrase, salt, iterations);
    final box = await AesGcm.with256bits().encrypt(utf8.encode(plain), secretKey: key, nonce: nonce, aad: _aad(iterations));
    return jsonEncode({
      'format': format,
      'v': version,
      'kdf': kdfName,
      'iter': iterations,
      'salt': base64.encode(salt),
      'nonce': base64.encode(nonce),
      'ct': base64.encode(box.cipherText),
      'mac': base64.encode(box.mac.bytes),
    });
  }

  static Future<String> _decryptCore(String text, String passphrase) async {
    final Map<String, dynamic> j;
    try {
      final d = jsonDecode(text);
      if (d is! Map<String, dynamic> || d['format'] != format) throw const FormatException('not a Catenna backup');
      j = d;
    } catch (_) {
      throw const BackupDecryptException(DecryptFailure.notBackup);
    }
    if (j['v'] != version || j['kdf'] != kdfName) {
      throw const BackupDecryptException(DecryptFailure.otherVersion);
    }
    final iter = j['iter'];
    if (iter is! int || iter < 1000 || iter > _maxAcceptedIterations) {
      throw const BackupDecryptException(DecryptFailure.badHeader);
    }
    final List<int> salt, nonce, ct, mac;
    try {
      salt = base64.decode(j['salt'] as String);
      nonce = base64.decode(j['nonce'] as String);
      ct = base64.decode(j['ct'] as String);
      mac = base64.decode(j['mac'] as String);
      if (salt.length < 16 || nonce.length != 12 || mac.length != 16) throw const FormatException('bad parameters');
    } catch (_) {
      throw const BackupDecryptException(DecryptFailure.badHeader); // повреждённая копия — не «неверный пароль»
    }
    try {
      final key = await _derive(passphrase, salt, iter);
      final clear = await AesGcm.with256bits().decrypt(SecretBox(ct, nonce: nonce, mac: Mac(mac)), secretKey: key, aad: _aad(iter));
      return utf8.decode(clear);
    } on SecretBoxAuthenticationError {
      throw const BackupDecryptException(DecryptFailure.wrongPassword);
    } catch (_) {
      throw const BackupDecryptException(DecryptFailure.wrongPassword);
    }
  }
}

Future<String> _encryptJob(List<Object> a) => BackupCipher._encryptCore(a[0] as String, a[1] as String, a[2] as int);
Future<String> _decryptJob(List<Object> a) => BackupCipher._decryptCore(a[0] as String, a[1] as String);
