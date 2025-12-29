import 'package:drift/drift.dart';


class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(max: 208) ();
  IntColumn get category_id => integer()();
  DateTimeColumn get Transaction_date => dateTime()();
  IntColumn get Amount => integer()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}