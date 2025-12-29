import 'package:calendar_appbar/calendar_appbar.dart';
import 'package:cash_flow/pages/category_page.dart';
import 'package:cash_flow/pages/home_page.dart';
import 'package:cash_flow/pages/transaction_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cash_flow/pages/Models/database.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late DateTime selectedDate;
  late List<Widget> _children;
  late int currentIndex;

  final database = AppDb.instance;
  List<DateTime> eventDates = [];

  @override
  void initState() {
    updateView(0, DateTime.now());
    super.initState();
    database.getEventsRepo().listen((dates) {
      if (mounted) {
        setState(() {
          eventDates = dates; // Update list event saat data berubah
        });
      }
    });
  }

  void updateView(int index, DateTime? date) {
    setState(() {
      if (date != null) {
        selectedDate = date;
      }
      currentIndex = index;
      // Memastikan child halaman mendapatkan instance tanggal terbaru
      _children = [HomePage(selectedDate: selectedDate), const CategoryPage()];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: (currentIndex == 0)
          ? CalendarAppBar(
              locale: 'id',
              accent: Colors.green,
              backButton: false,
              events: eventDates,

              onDateChanged: (value) {
                setState(() {
                  selectedDate = value;
                  updateView(0, selectedDate);
                });
              },
              firstDate: DateTime.now().subtract(Duration(days: 140)),
              lastDate: DateTime.now(),
            )
          : PreferredSize(
              child: Container(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 36,
                    horizontal: 16,
                  ),
                  child: Text(
                    'Categories',
                    style: GoogleFonts.montserrat(fontSize: 20),
                  ),
                ),
              ),
              preferredSize: Size.fromHeight(100),
            ),
      floatingActionButton: Visibility(
        visible: (currentIndex == 0),
        child: FloatingActionButton(
          onPressed: () async {
            // Tambahkan async
            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) =>
                    const TransactionPage(transactionWithCategory: null),
              ),
            );

            // Jika halaman ditutup dengan Navigator.pop(context, true)
            if (result == true) {
              setState(() {
                // Memperbarui view agar HomePage mendapatkan referensi tanggal terbaru
                updateView(currentIndex, selectedDate);
              });
            }
          },
          backgroundColor: Colors.green,
          child: const Icon(Icons.add),
        ),
      ),
      body: _children[currentIndex],

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              onPressed: () {
                updateView(0, DateTime.now());
              },
              icon: Icon(Icons.home),
            ),
            SizedBox(width: 20),
            IconButton(
              onPressed: () {
                updateView(1, null);
              },
              icon: Icon(Icons.list),
            ),
          ],
        ),
      ),
    );
  }
}
