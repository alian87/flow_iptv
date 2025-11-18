import 'package:drift/drift.dart';

class LiveStreams extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get serverId => integer()();
  IntColumn get categoryId => integer()();
  TextColumn get streamId => text()();
  TextColumn get name => text()();
  TextColumn get streamIcon => text().nullable()();
  TextColumn get epgChannelId => text().nullable()();
  TextColumn get added => text().nullable()();
}

