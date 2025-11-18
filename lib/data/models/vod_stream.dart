import 'package:drift/drift.dart';

class VodStreams extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get serverId => integer()();
  IntColumn get categoryId => integer()();
  TextColumn get streamId => text()();
  TextColumn get name => text()();
  TextColumn get streamIcon => text().nullable()();
  TextColumn get containerExtension => text().nullable()();
  TextColumn get rating => text().nullable()();
  TextColumn get year => text().nullable()();
  TextColumn get duration => text().nullable()();
}

