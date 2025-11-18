import 'package:drift/drift.dart';

class Series extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get serverId => integer()();
  IntColumn get categoryId => integer()();
  TextColumn get seriesId => text()();
  TextColumn get name => text()();
  TextColumn get cover => text().nullable()();
  TextColumn get plot => text().nullable()();
  TextColumn get cast => text().nullable()();
  TextColumn get releaseDate => text().nullable()();
  TextColumn get rating => text().nullable()();
}

