import 'package:cash_flow/pages/Models/database.dart';
import 'package:cash_flow/pages/Models/transaction_with_category.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

class TransactionPage extends StatefulWidget {
  final TransactionWithCategory? transactionWithCategory;
  const TransactionPage({Key? key, required this.transactionWithCategory})
    : super(key: key);

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  final AppDb dataBase = AppDb.instance;
  bool isExpense = true;
  late int type;
  List<String> list = ['Makan', 'Transport', 'Hiburan', 'Tagihan', 'Lainnya'];
  late String dropdownValue = list.first;
  TextEditingController amountController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController deskripsiController = TextEditingController();
  Category? selectedCategory;

  Future insert(
    int amount,
    DateTime date,
    String nameDeskripsi,
    int categoryId,
  ) async {
    DateTime now = DateTime.now();
    // Tambahkan 'await' di sini agar program menunggu database selesai memproses
    await dataBase
        .into(dataBase.transactions)
        .insertReturning(
          TransactionsCompanion.insert(
            name: nameDeskripsi,
            category_id: categoryId,
            Amount: amount,
            Transaction_date: date,
            updatedAt: now,
            createdAt: now,
          ),
        );
  }

  Future<List<Category>> getAllCategory(int type) async {
    return await dataBase.getAllCategoryRepo(type);
  }

  Future update(
    int transactionId,
    int Amount,
    int categoryId,
    DateTime transactionDate,
    String nameDeskripsi,
  ) async {
    return await dataBase.updateTransactionRepo(
      transactionId,
      Amount,
      categoryId,
      transactionDate,
      nameDeskripsi,
    );
  }

  @override
  void initState() {
    if (widget.transactionWithCategory != null) {
      updateTransactionView(widget.transactionWithCategory!);
    } else {
      type = 2;
    }
    // TODO: implement initState

    super.initState();
  }

  void updateTransactionView(TransactionWithCategory transactionWithCategory) {
    amountController.text = transactionWithCategory.transaction.Amount
        .toString();
    deskripsiController.text = transactionWithCategory.transaction.name;
    dateController.text = DateFormat(
      'yyyy-MM-dd',
    ).format(transactionWithCategory.transaction.Transaction_date);
    type = transactionWithCategory.category.type;
    (type == 2) ? isExpense = true : isExpense = false;
    selectedCategory =
        transactionWithCategory.category; // 1 = income, 2 = expense
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- PERBAIKAN 1: Bikin AppBar jadi Hijau ---
      appBar: AppBar(
        title: Text("Add Transaction"),
        backgroundColor: Colors.green, // Background hijau
        foregroundColor: Colors.white, // Teks & Ikon putih
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Switch(
                      value: isExpense,
                      onChanged: (bool value) {
                        setState(() {
                          isExpense = value;
                          type = (isExpense) ? 2 : 1;
                          selectedCategory = null;
                        });
                      },
                      inactiveTrackColor: Colors.green[200],
                      inactiveThumbColor: Colors.green,
                      activeThumbColor: Colors.red,
                    ),
                    SizedBox(width: 10),
                    Text(
                      isExpense ? "Expense" : "Income",
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number, // Keyboard angka
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, // Cuma boleh angka
                    CurrencyInputFormatter(), // Class formatter (kita buat di bawah)
                  ],
                  decoration: InputDecoration(
                    border: UnderlineInputBorder(),
                    labelText: "Amount",
                    prefixText: "Rp ", // Tambahan biar ada 'Rp' di depannya
                  ),
                ),
              ),
              SizedBox(height: 25),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('Category', style: TextStyle(fontSize: 16)),
              ),

              FutureBuilder<List<Category>>(
                future: getAllCategory(type),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else {
                    if (snapshot.hasData) {
                      if (snapshot.data!.length > 0) {
                        selectedCategory = (selectedCategory == null)
                            ? snapshot.data!.first
                            : selectedCategory;
                        print('DATA NIH : ' + snapshot.toString());
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: DropdownButton<Category>(
                            value: (selectedCategory == null)
                                ? snapshot.data!.first
                                : selectedCategory,
                            isExpanded: true,
                            icon: Icon(Icons.arrow_downward),
                            items: snapshot.data!.map((Category item) {
                              return DropdownMenuItem<Category>(
                                value: item,
                                child: Text(item.name),
                              );
                            }).toList(),
                            onChanged: (Category? value) {
                              setState(() {
                                selectedCategory = value;
                              });
                            },
                          ),
                        );
                      } else {
                        return Center(child: Text('Data Kosong'));
                      }
                    } else {
                      return Center(child: Text('Tidak Ada Data'));
                    }
                  }
                },
              ),

              SizedBox(height: 25),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  readOnly: true,
                  controller: dateController,
                  decoration: InputDecoration(labelText: 'Enter Date'),
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2101),
                    );

                    if (pickedDate != null) {
                      String formattedDate = DateFormat(
                        'yyyy-MM-dd',
                      ).format(pickedDate);
                      dateController.text = formattedDate;
                    }
                  },
                ),
              ),
              SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TextFormField(
                  controller: deskripsiController,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    border: UnderlineInputBorder(),
                    labelText: "Deskripsi",
                  ),
                ),
              ),
              SizedBox(height: 25),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    // Cek jika field kosong
                    if (amountController.text.isEmpty ||
                        dateController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Jumlah uang dan tanggal harus diisi!"),
                        ),
                      );
                      return;
                    }

                    // Gunakan tryParse agar lebih aman
                    int? amount = int.tryParse(
                      amountController.text.replaceAll('.', ''),
                    );
                    if (amount == null) return;

                    if (widget.transactionWithCategory == null) {
                      // Logika INSERT (Simpan Baru)
                      await insert(
                        amount,
                        DateTime.parse(dateController.text),
                        deskripsiController.text,
                        selectedCategory!.id,
                      );
                    } else {
                      // Logika UPDATE (Edit Data) - INI YANG BARU
                      await update(
                        widget.transactionWithCategory!.transaction.id,
                        amount,
                        selectedCategory!.id,
                        DateTime.parse(dateController.text),
                        deskripsiController.text,
                      );
                    }

                    // Tutup halaman dan kirim sinyal 'true' agar Home refresh
                    Navigator.pop(context, true);
                  },
                  child: Text("Save"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    double value = double.parse(newValue.text);

    final formatter = NumberFormat.currency(
      locale: 'id',
      symbol: '',
      decimalDigits: 0,
    );

    String newText = formatter.format(value);

    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
