import 'package:drift/drift.dart';

class Wallet extends Table {
  IntColumn get id => integer()();
  IntColumn get balancePaise => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Holdings extends Table {
  TextColumn get symbol => text()();
  IntColumn get qty => integer()();
  IntColumn get totalCostPaise => integer()();

  @override
  Set<Column<Object>> get primaryKey => {symbol};
}

class Orders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get symbol => text()();
  TextColumn get side => text()();
  IntColumn get qty => integer()();
  IntColumn get pricePaise => integer()();
  IntColumn get valuePaise => integer()();
  DateTimeColumn get createdAt => dateTime()();
}
