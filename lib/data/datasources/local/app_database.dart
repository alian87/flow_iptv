import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/foundation.dart';
import '../../models/server.dart';
import '../../models/category.dart';
import '../../models/live_stream.dart';
import '../../models/vod_stream.dart';
import '../../models/series.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Servers,
  Categories,
  LiveStreams,
  VodStreams,
  Series,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // Adicionar coluna lastCheck na tabela servers
          await m.addColumn(servers, servers.lastCheck);
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'iptv_manager.db'));
      
      // Garantir que o diretório existe
      if (!await dbFolder.exists()) {
        await dbFolder.create(recursive: true);
      }
      
      debugPrint('Inicializando banco de dados em: ${file.path}');
      final database = NativeDatabase(file);
      debugPrint('Banco de dados inicializado com sucesso');
      return database;
    } catch (e, stackTrace) {
      debugPrint('ERRO ao inicializar banco de dados: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  });
}

