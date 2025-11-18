import 'package:drift/drift.dart';

class Servers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get m3uUrl => text()();
  TextColumn get baseUrl => text()();
  TextColumn get username => text()();
  TextColumn get password => text()();
  TextColumn get observations => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('offline'))();
  DateTimeColumn get lastSync => dateTime().nullable()();
  DateTimeColumn get lastCheck => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

