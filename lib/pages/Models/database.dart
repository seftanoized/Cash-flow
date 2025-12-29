import 'dart:io';

import 'package:cash_flow/pages/Models/transaction_with_category.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

// --- IMPORT FILE TABEL
import 'category.dart';
import 'transaction.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Categories, Transactions])
class AppDb extends _$AppDb {
  // TAMBAHKAN BARIS INI UNTUK SINGLETON
  static final AppDb instance = AppDb._internal();
  AppDb._internal() : super(_openConnection());

  // Ambil semua daftar tanggal yang ada transaksinya
Stream<List<DateTime>> getEventsRepo() {
  return select(transactions).watch().map((rows) {
    // Mengambil hanya kolom tanggalnya saja
    return rows.map((row) => row.Transaction_date).toList();
  });
}

  @override
  int get schemaVersion => 1;

  // crud category

  Future<List<Category>> getAllCategoryRepo(int type) async {
    return await (select(
      categories,
    )..where((tbl) => tbl.type.equals(type))).get();
  }

  Future updeteCategoryRepo(int id, String name) async {
    return await (update(categories)..where((tbl) => tbl.id.equals(id))).write(
      CategoriesCompanion(name: Value(name)),
    );
  }

  Future deleteCategoryRepo(int id) async {
    return await (delete(categories)..where((tbl) => tbl.id.equals(id))).go();
  }

  //Transaksi

  Stream<List<TransactionWithCategory>> getTransactionByDateRepo(
    DateTime date,
  ) {
    // Buat batas awal (00:00:00) dan batas akhir (23:59:59) hari tersebut
    final start = DateTime(date.year, date.month, date.day);
    final end = start
        .add(const Duration(days: 1))
        .subtract(const Duration(seconds: 1));

    final query =
        (select(transactions).join([
            innerJoin(
              categories,
              categories.id.equalsExp(transactions.category_id),
            ),
          ])
          // UBAH BARIS INI: Gunakan isBetweenValues
          ..where(transactions.Transaction_date.isBetweenValues(start, end)));

    return query.watch().map((rows) {
      return rows.map((row) {
        return TransactionWithCategory(
          row.readTable(transactions),
          row.readTable(categories),
        );
      }).toList();
    });
  }

  Future updateTransactionRepo(
    int id,
    int Amount,
    int categoryId,
    DateTime transactionDate,
    String nameDeskripsi,
  ) async {
    return await (update(
      transactions,
    )..where((tbl) => tbl.id.equals(id))).write(
      TransactionsCompanion(
        name: Value(nameDeskripsi),
        Amount: Value(Amount),
        category_id: Value(categoryId),
        Transaction_date: Value(transactionDate),
      ),
    );
  }

  Future deleteTransactionRepo(int id) async {
    return await (delete(transactions)..where((tbl) => tbl.id.equals(id))).go();
  }

  // Fungsi Rekapitulasi Bulanan menggunakan Query Builder
  Stream<int> getSumTransactionRepo(int type, DateTime date) {
    // Menentukan batas awal (tanggal 1) dan batas akhir bulan tersebut
    final firstDayOfMonth = DateTime(date.year, date.month, 1);
    final lastDayOfMonth = DateTime(date.year, date.month + 1, 0);

    // Membuat ekspresi untuk menjumlahkan kolom Amount
    final sumAmount = transactions.Amount.sum();

    // Membangun query dengan Join antara tabel transaksi dan kategori
    final query = selectOnly(transactions).join([
      innerJoin(categories, categories.id.equalsExp(transactions.category_id)),
    ]);

    // Memberikan filter berdasarkan tipe (Income/Expense) dan rentang tanggal
    query.where(
      categories.type.equals(type) &
          transactions.Transaction_date.isBetweenValues(
            firstDayOfMonth,
            lastDayOfMonth,
          ),
    );

    // Menambahkan kolom hasil penjumlahan ke dalam query
    query.addColumns([sumAmount]);

    // Menggunakan watch() agar UI terupdate secara real-time saat ada perubahan data
    return query.watch().map((row) {
      if (row.isEmpty) return 0;
      return row.first.read(sumAmount) ?? 0;
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase(file);
  });
}
