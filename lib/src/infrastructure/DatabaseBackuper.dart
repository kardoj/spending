import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:spending/src/infrastructure/database_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../configuration.dart';

class DatabaseBackuper {
  static Future backupAndroid() async {
    var appDatabaseFile = File(await _getAppDatabasePath());
    var databaseFileBytes = appDatabaseFile.readAsBytesSync();
    var bytes = ByteData.view(databaseFileBytes.buffer);
    final buffer = bytes.buffer;

    var downloadsPath = await _getAndroidDownloadsDirectoryPath();
    var databaseFileName = Configuration.databaseFileName;
    var backupFile = File(join(downloadsPath, 'exported-$databaseFileName'));

    await _closeDatabase();
    backupFile.writeAsBytes(buffer.asUint8List(
        databaseFileBytes.offsetInBytes, databaseFileBytes.lengthInBytes));
  }

  static Future restoreAndroid(File backupFile) async {
    var appDatabasePath = await _getAppDatabasePath();

    await _closeDatabase();
    await backupFile.copy(appDatabasePath);
  }

  static Future<String> _getAppDatabasePath() async {
    return join(await getDatabasesPath(), Configuration.databaseFileName);
  }

  static Future<String> _getAndroidDownloadsDirectoryPath() async {
    // See also: spending\android\app\src\main\kotlin\kj\spending\spending\MainActivity.kt
    const platform = MethodChannel('com.example/downloads');
    return await platform.invokeMethod('getDownloadsPath');
  }

  static Future _closeDatabase() async {
    var database = await DatabaseProvider.getInstance();
    await database.close();
  }
}