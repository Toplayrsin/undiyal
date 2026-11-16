import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/utils/date_utils.dart';
import 'app_database.dart';

class BackupService {
  BackupService._();

  /// Checkpoints the WAL log and exports untiyal_v5.db as a shareable SQLite file
  static Future<bool> exportBackup() async {
    try {
      final db = await AppDatabase.instance.database;
      // 1. Checkpoint WAL into primary DB file
      await db.execute('PRAGMA wal_checkpoint(TRUNCATE);');

      final dbPath = await getDatabasesPath();
      final sourceFile = File(p.join(dbPath, 'untiyal_v5.db'));

      if (!await sourceFile.exists()) {
        return false;
      }

      final dateStr = AppDateUtils.getTodayDateString();
      final tempDir = await getTemporaryDirectory();
      final backupFileName = 'untiyal_backup_$dateStr.sqlite';
      final backupFile = File(p.join(tempDir.path, backupFileName));

      // Copy source file to temp directory
      await sourceFile.copy(backupFile.path);

      // Invoke native share sheet to let user save to Downloads, Drive, or Files
      final xFile = XFile(backupFile.path, mimeType: 'application/x-sqlite3');
      final result = await Share.shareXFiles([xFile], text: 'Untiyal SQLite Backup ($dateStr)');

      return result.status == ShareResultStatus.success || result.status == ShareResultStatus.dismissed;
    } catch (_) {
      return false;
    }
  }

  /// Restores SQLite binary database from user-selected .sqlite or .db file
  static Future<bool> restoreBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
      );

      if (result == null || result.files.isEmpty) {
        return false;
      }

      final pickedPath = result.files.single.path;
      if (pickedPath == null) return false;

      final pickedFile = File(pickedPath);
      if (!await pickedFile.exists()) return false;

      // 1. Close active SQLite connection cleanly to eliminate lock collisions
      await AppDatabase.instance.closeDatabase();

      final dbPath = await getDatabasesPath();
      final targetPath = p.join(dbPath, 'untiyal_v5.db');

      // 2. Remove existing db and auxiliary journal files (-wal, -shm)
      final mainDb = File(targetPath);
      final walFile = File('$targetPath-wal');
      final shmFile = File('$targetPath-shm');

      if (await mainDb.exists()) await mainDb.delete();
      if (await walFile.exists()) await walFile.delete();
      if (await shmFile.exists()) await shmFile.delete();

      // 3. Copy picked backup file to active SQLite location
      await pickedFile.copy(targetPath);

      // 4. Reopen connection to verify integrity
      await AppDatabase.instance.database;

      return true;
    } catch (_) {
      return false;
    }
  }
}
