import 'dart:typed_data';

abstract class BackupService {
  Future<String> exportEncryptedBackup({required String masterPassword});

  Future<int> importEncryptedBackup({
    required String filePath,
    required String oldMasterPassword,
  });

  Future<bool> verifyBackup({
    required String filePath,
    String? masterPassword,
    Uint8List? masterKey,
  });
}
