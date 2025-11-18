import 'package:drift/drift.dart';

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get serverId => integer()();
  TextColumn get categoryId => text()();
  TextColumn get categoryName => text()();
  TextColumn get type => text()(); // live/vod/series
}

