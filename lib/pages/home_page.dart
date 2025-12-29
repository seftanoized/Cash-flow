import 'package:cash_flow/pages/Models/database.dart';
import 'package:cash_flow/pages/Models/transaction_with_category.dart';
import 'package:cash_flow/pages/transaction_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  final DateTime selectedDate;
  const HomePage({Key? key, required this.selectedDate}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AppDb database = AppDb.instance;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //dashboard menampilkan total income & expense
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          child: Icon(Icons.download, color: Colors.green),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        SizedBox(width: 15),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Income",
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: 15),
                            // GANTI TEKS STATIS DENGAN INI:
                            StreamBuilder<int>(
                              stream: database.getSumTransactionRepo(
                                1,
                                widget.selectedDate,
                              ), // 1 = Expense
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Text(
                                    "...",
                                    style: GoogleFonts.montserrat(
                                      color: Colors.white,
                                    ),
                                  );
                                }
                                return Text(
                                  NumberFormat.currency(
                                    locale: 'id_ID',
                                    symbol: 'Rp ',
                                    decimalDigits: 0,
                                  ).format(snapshot.data ?? 0),
                                  style: GoogleFonts.montserrat(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          child: Icon(Icons.upload, color: Colors.red),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        SizedBox(width: 15),
                        // Di dalam Row Income
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Expense",
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: 15),
                            // GANTI TEKS STATIS DENGAN INI:
                            StreamBuilder<int>(
                              stream: database.getSumTransactionRepo(
                                2,
                                widget.selectedDate,
                              ), // 2 = Income
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Text(
                                    "...",
                                    style: GoogleFonts.montserrat(
                                      color: Colors.white,
                                    ),
                                  );
                                }
                                return Text(
                                  NumberFormat.currency(
                                    locale: 'id_ID',
                                    symbol: 'Rp ',
                                    decimalDigits: 0,
                                  ).format(snapshot.data ?? 0),
                                  style: GoogleFonts.montserrat(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            //text transaction
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Transaction",
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            StreamBuilder<List<TransactionWithCategory>>(
              stream: database.getTransactionByDateRepo(widget.selectedDate),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else {
                  if (snapshot.hasData) {
                    // Cukup ubah baris di bawah ini:
                    if (snapshot.data!.isNotEmpty) {
                      return ListView.builder(
                        shrinkWrap: true,
                        // WAJIB: Agar scroll halaman utama lancar
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Card(
                              elevation: 10,
                              child: ListTile(
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.delete),
                                      onPressed: () async {
                                        await database.deleteTransactionRepo(
                                          snapshot.data![index].transaction.id,
                                        );
                                      },
                                    ),
                                    SizedBox(width: 10),
                                    IconButton(
                                      icon: Icon(Icons.edit),
                                      onPressed: () async {
                                        // 1. Tambah async di sini
                                        await Navigator.of(context).push(
                                          // 2. Tambah await di sini
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                TransactionPage(
                                                  transactionWithCategory:
                                                      snapshot.data![index],
                                                ),
                                          ),
                                        );

                                        // 3. Tambahkan setState untuk refresh tampilan setelah edit selesai
                                        setState(() {});
                                      },
                                    ),
                                  ],
                                ),

                                title: Text(
                                  NumberFormat.currency(
                                    locale: 'id_ID',
                                    symbol: 'Rp ',
                                    decimalDigits: 0,
                                  ).format(
                                    snapshot.data![index].transaction.Amount,
                                  ),
                                ),
                                subtitle: Text(
                                  snapshot.data![index].category.name +
                                      " (" +
                                      snapshot.data![index].transaction.name +
                                      ")",
                                ), // Menampilkan nama kategori
                                leading: Container(
                                  child:
                                      (snapshot.data![index].category.type == 1)
                                      ? Icon(
                                          Icons.download,
                                          color: Colors.green,
                                        )
                                      : Icon(Icons.upload, color: Colors.red),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      return Center(child: Text("Data transaksi masih kosong"));
                    }
                  } else {
                    return Center(child: Text("Tidak ada transaksi"));
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
