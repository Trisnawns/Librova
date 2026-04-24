import 'package:flutter/material.dart';
import 'package:librova/config/app_theme.dart';
import 'package:librova/services/book_service.dart';
import 'package:librova/models/book.dart';
import 'package:librova/screens/home/home_screen.dart';
import 'package:librova/screens/reviews/reviews_screen.dart';
import 'package:librova/screens/profile/profile_screen.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  final BookService _bookService = BookService();
  late Future<List<Book>> _finishedBooksFuture;
  
  // ✅ Mulai dari bulan SEKARANG
  DateTime _displayMonth = DateTime.now();
  // ✅ null = belum pilih tanggal
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _finishedBooksFuture = _getFinishedBooks();
  }

  Future<List<Book>> _getFinishedBooks() async {
    final allBooks = await _bookService.getBooks();
    return allBooks.where((b) => 
      b.status == 'selesai' && 
      b.review != null && 
      b.review!.isNotEmpty
    ).toList();
  }

  // ✅ Ambil buku di tanggal tertentu
  List<Book> _getBooksOnDate(List<Book> books, DateTime date) {
    return books.where((book) {
      if (book.dateFinished == null) return false;
      final df = book.dateFinished!;
      return df.year == date.year && df.month == date.month && df.day == date.day;
    }).toList();
  }

  // ✅ Dapatkan tanggal yang ada buku di bulan yang ditampilkan
  Set<int> _getDatesWithBooks(List<Book> books) {
    Set<int> dates = {};
    for (var book in books) {
      if (book.dateFinished != null) {
        final df = book.dateFinished!;
        // HANYA tanggal di bulan yang sedang ditampilkan
        if (df.year == _displayMonth.year && df.month == _displayMonth.month) {
          dates.add(df.day);
        }
      }
    }
    return dates;
  }

  // ✅ Pindah ke bulan sebelumnya
  void _previousMonth() {
    setState(() {
      _displayMonth = DateTime(_displayMonth.year, _displayMonth.month - 1);
      _selectedDate = null; // Reset pilihan tanggal
    });
  }

  // ✅ Pindah ke bulan berikutnya
  void _nextMonth() {
    setState(() {
      _displayMonth = DateTime(_displayMonth.year, _displayMonth.month + 1);
      _selectedDate = null; // Reset pilihan tanggal
    });
  }

  // ✅ Pilih tanggal di kalender
  void _selectDate(int day) {
    setState(() {
      // Pastikan tanggal sesuai dengan bulan yang ditampilkan
      _selectedDate = DateTime(_displayMonth.year, _displayMonth.month, day);
      print('📅 Tanggal dipilih: ${_selectedDate!.day} ${_getMonthName(_selectedDate!.month)} ${_selectedDate!.year}');
    });
  }

  String _getMonthName(int month) {
    const months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
                    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final sh = MediaQuery.of(context).size.height;
    
    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) {
          return [
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.only(top: sh * 0.06, left: sw * 0.065, right: sw * 0.065, bottom: sh * 0.04),
                decoration: const BoxDecoration(
                  color: AppTheme.primaryBlue,
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pencapaian', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 5),
                    Text('Jejak progres membacamu.', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
                    const SizedBox(height: 30),
                    FutureBuilder<List<Book>>(
                      future: _finishedBooksFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                        if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
                        final books = snapshot.data ?? [];
                        final dates = _getDatesWithBooks(books);
                        return _buildCalendar(dates, sw, sh);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
        body: FutureBuilder<List<Book>>(
          future: _finishedBooksFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
            
            final books = snapshot.data ?? [];
            
            // ✅ Ambil buku berdasarkan tanggal yang dipilih
            List<Book> booksToShow = [];
            if (_selectedDate != null) {
              booksToShow = _getBooksOnDate(books, _selectedDate!);
              print('📚 Menampilkan ${booksToShow.length} buku untuk tanggal ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}');
            }

            return SingleChildScrollView(
              padding: EdgeInsets.all(sw * 0.055),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.only(bottom: sw * 0.02),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.primaryBlue, width: 3))),
                    child: Text(
                      _selectedDate != null 
                          ? 'Buku Selesai - ${_selectedDate!.day} ${_getMonthName(_selectedDate!.month)} ${_selectedDate!.year}'
                          : 'Buku Selesai - ${_getMonthName(_displayMonth.month)} ${_displayMonth.year}',
                      style: TextStyle(fontSize: sw * 0.045, fontWeight: FontWeight.w700, color: AppTheme.darkText),
                    ),
                  ),
                  SizedBox(height: sh * 0.022),
                  if (_selectedDate == null)
                    Center(child: Text('Pilih tanggal di kalender', style: TextStyle(color: AppTheme.lightText, fontSize: sw * 0.038)))
                  else if (booksToShow.isEmpty)
                    Center(child: Text('Tidak ada buku selesai', style: TextStyle(color: AppTheme.lightText, fontSize: sw * 0.038)))
                  else
                    ...booksToShow.map((b) => _buildBookCard(b, sw)).toList(),
                  SizedBox(height: sh * 0.1),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  //bagian kalender
  Widget _buildCalendar(Set<int> datesWithBooks, double sw, double sh) {
    final daysInMonth = DateTime(_displayMonth.year, _displayMonth.month + 1, 0).day;
    final firstDayOfMonth = DateTime(_displayMonth.year, _displayMonth.month, 1);
    final startingWeekday = firstDayOfMonth.weekday - 1; // 0 = Senin

    return Container(
      margin: EdgeInsets.symmetric(horizontal: sw * 0.02),
      padding: EdgeInsets.all(sw * 0.05),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)]),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_getMonthName(_displayMonth.month)} ${_displayMonth.year}', style: TextStyle(fontSize: sw * 0.048, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
              Row(
                children: [
                  _calBtn(Icons.chevron_left, _previousMonth, sw),
                  SizedBox(width: sw * 0.03),
                  _calBtn(Icons.chevron_right, _nextMonth, sw),
                ],
              ),
            ],
          ),
          SizedBox(height: sh * 0.025),
          Row(children: ['Sen','Sel','Rab','Kam','Jum','Sab','Min'].map((d) => Expanded(child: Center(child: Text(d, style: TextStyle(fontSize: sw * 0.032, color: AppTheme.lightText, fontWeight: FontWeight.w600))))).toList()),
          SizedBox(height: sh * 0.015),
          ..._buildWeeks(daysInMonth, startingWeekday, datesWithBooks, sw),
        ],
      ),
    );
  }

  Widget _calBtn(IconData icon, VoidCallback onTap, double sw) {
    return GestureDetector(
      onTap: onTap,
      child: Container(padding: EdgeInsets.all(sw * 0.025), decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: AppTheme.primaryBlue, size: sw * 0.055)),
    );
  }

  List<Widget> _buildWeeks(int days, int offset, Set<int> datesWithBooks, double sw) {
  List<Widget> weeks = [];

  // ✅ Growable list - bisa di-add
  List<int?> cells = [for (int i = 0; i < offset; i++) null];
  for (int d = 1; d <= days; d++) cells.add(d);
  while (cells.length % 7 != 0) cells.add(null);

  for (int i = 0; i < cells.length; i += 7) {
    List<Widget> week = [];
    for (int j = i; j < i + 7; j++) {
      final day = cells[j];
      if (day == null) {
        week.add(const Expanded(child: SizedBox()));
      } else {
        final hasBooks = datesWithBooks.contains(day);
        final isSelected = _selectedDate != null &&
                           _selectedDate!.day == day &&
                           _selectedDate!.month == _displayMonth.month &&
                           _selectedDate!.year == _displayMonth.year;

        week.add(
          Expanded(
            child: GestureDetector(
              onTap: hasBooks ? () => _selectDate(day) : null,
              child: Container(
                height: sw * 0.105,
                margin: EdgeInsets.all(sw * 0.005),
                decoration: BoxDecoration(
                  color: hasBooks ? AppTheme.primaryBlue : Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
                ),
                child: Center(
                  child: Text(
                    '$day',
                    style: TextStyle(
                      fontSize: sw * 0.04,
                      fontWeight: FontWeight.w600,
                      color: hasBooks ? Colors.white : Colors.grey[600],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }
    weeks.add(Padding(
      padding: EdgeInsets.only(bottom: sw * 0.015),
      child: Row(children: week),
    ));
  }
  return weeks;
}

  Widget _buildBookCard(Book book, double sw) {
    return Container(
      margin: EdgeInsets.only(bottom: sw * 0.04),
      padding: EdgeInsets.all(sw * 0.05),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border(left: BorderSide(color: AppTheme.primaryBlue.withOpacity(0.6), width: 4)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: sw * 0.12,
                height: sw * 0.12,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [AppTheme.primaryBlue.withOpacity(0.2), AppTheme.primaryBlue.withOpacity(0.4)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.check_circle_rounded, color: AppTheme.primaryBlue, size: sw * 0.065),
              ),
              SizedBox(width: sw * 0.035),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, style: TextStyle(fontSize: sw * 0.042, fontWeight: FontWeight.w700, color: AppTheme.darkText)),
                    SizedBox(height: sw * 0.008),
                    Text(book.author, style: TextStyle(fontSize: sw * 0.032, color: AppTheme.lightText)),
                    SizedBox(height: sw * 0.01),
                    // ✅ BINTANG RATING
                    if (book.rating != null && book.rating! > 0)
                      Row(
                        children: List.generate(5, (index) {
                          final rating = book.rating!;
                          if (index < rating.floor()) {
                            // Bintang penuh
                            return Icon(Icons.star_rounded, color: Colors.amber[600], size: sw * 0.045);
                          } else if (index < rating && rating % 1 >= 0.5) {
                            // Bintang setengah
                            return Icon(Icons.star_half_rounded, color: Colors.amber[600], size: sw * 0.045);
                          } else {
                            // Bintang kosong
                            return Icon(Icons.star_outline_rounded, color: Colors.amber[300], size: sw * 0.045);
                          }
                        }),
                      ),
                  ],
                ),
              ),
            ],
          ),
          // ✅ CATATAN/REVIEW
          if (book.review != null && book.review!.isNotEmpty) ...[
            SizedBox(height: sw * 0.035),
            Container(
              padding: EdgeInsets.all(sw * 0.03),
              decoration: BoxDecoration(
                color: AppTheme.bgCream,
                borderRadius: BorderRadius.circular(12),
                border: Border(left: BorderSide(color: AppTheme.primaryBlue.withOpacity(0.3), width: 2)),
              ),
              child: Text(
                '"${book.review}"',
                style: TextStyle(fontSize: sw * 0.034, color: AppTheme.darkText, height: 1.5, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 70,
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -5))], borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          GestureDetector(onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen())), child: _navItem(false, Icons.book_rounded, Icons.book, 'Buku')),
          GestureDetector(onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ReviewsScreen())), child: _navItem(false, Icons.lightbulb_outline_rounded, Icons.lightbulb, 'Review')),
          GestureDetector(onTap: () {}, child: _navItem(true, Icons.emoji_events_outlined, Icons.emoji_events, 'Pencapaian')),
          GestureDetector(onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ProfileScreen())), child: _navItem(false, Icons.person_outline_rounded, Icons.person, 'Profil')),
        ],
      ),
    );
  }

  Widget _navItem(bool sel, IconData outline, IconData filled, String label) {
    return Expanded(child: AnimatedContainer(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut, margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(color: sel ? AppTheme.primaryBlue.withOpacity(0.12) : Colors.transparent, borderRadius: BorderRadius.circular(18)),
      child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedContainer(duration: const Duration(milliseconds: 250), padding: EdgeInsets.symmetric(horizontal: sel ? 12 : 8, vertical: sel ? 8 : 6),
          decoration: BoxDecoration(color: sel ? AppTheme.primaryBlue : Colors.transparent, borderRadius: BorderRadius.circular(14)),
          child: Icon(sel ? filled : outline, color: sel ? Colors.white : AppTheme.lightText, size: sel ? 24 : 22)),
        if (sel) AnimatedOpacity(opacity: 1.0, duration: const Duration(milliseconds: 250), child: Text(label, style: TextStyle(fontSize: 11, color: AppTheme.primaryBlue, fontWeight: FontWeight.w600))),
      ])));
  }
}