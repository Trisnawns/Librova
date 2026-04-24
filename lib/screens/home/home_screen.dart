import 'package:flutter/material.dart';
import 'package:librova/config/app_theme.dart';
import 'package:librova/services/book_service.dart';
import 'package:librova/models/book.dart';
import 'package:librova/screens/add_book/add_book_screen.dart';
import 'package:librova/screens/edit_book/edit_book_screen.dart';
import 'package:librova/screens/wishlist/wishlist_screen.dart';
import 'package:librova/screens/queue/queue_screen.dart';
import 'package:librova/screens/reviews/reviews_screen.dart';
import 'package:librova/screens/achievements/achievements_screen.dart';
import 'package:librova/screens/profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BookService _bookService = BookService();
  late Future<List<Book>> _booksFuture;
  int _selectedIndex = 0;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _booksFuture = _bookService.getBooks();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isFirstLoad) {
      setState(() {
        _booksFuture = _bookService.getBooks();
      });
    }
    _isFirstLoad = false;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: _buildHomeContent(screenWidth, screenHeight),
          ),
          const ReviewsScreen(),
          _buildPlaceholderScreen('Pencapaian', Icons.emoji_events),
          _buildPlaceholderScreen('Profil', Icons.person),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildHomeContent(double screenWidth, double screenHeight) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.only(
            top: screenHeight * 0.06,
            left: screenWidth * 0.065,
            right: screenWidth * 0.065,
            bottom: screenHeight * 0.025,
          ),
          decoration: const BoxDecoration(
            color: AppTheme.primaryBlue,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.elliptical(200, 40),
              bottomRight: Radius.elliptical(200, 40),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat datang :)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: screenWidth * 0.065,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: screenHeight * 0.006),
              Text(
                'Pertama, tambahkan buku.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: screenWidth * 0.038,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: screenHeight * 0.025),
              
              // ✅ Card "Mulai Membaca"
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(screenWidth * 0.065),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Mulai Membaca',
                      style: TextStyle(
                        fontSize: screenWidth * 0.052,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.darkText,
                        letterSpacing: 0.3,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.008),
                    Text(
                      'Catat progres buku yang sedang kamu baca sekarang.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: screenWidth * 0.035,
                        color: AppTheme.lightText,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.012),
                    
                    // ✅ TOMBOL TAMBAH BUKU
                    GestureDetector(
                      onTap: _showAddBookDialog,
                      child: Icon(
                        Icons.add_circle_outline_rounded,
                        size: 45,
                        color: AppTheme.primaryBlue.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.055,
            vertical: screenHeight * 0.02,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildSmallCard(
                      title: 'Daftar\nKeinginan',
                      icon: Icons.favorite_border_rounded,
                      status: 'daftar_keinginan',
                      screenWidth: screenWidth,
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.035),
                  Expanded(
                    child: _buildSmallCard(
                      title: 'Antrean\nBacaan',
                      icon: Icons.queue_rounded,
                      status: 'antrean',
                      screenWidth: screenWidth,
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.022),
              _buildCurrentlyReadingCard(screenWidth),
              SizedBox(height: screenHeight * 0.018),
              Container(
                padding: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppTheme.primaryBlue.withOpacity(0.25),
                      width: 3.5,
                    ),
                  ),
                ),
                child: Text(
                  'List Bacaan',
                  style: TextStyle(
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.darkText,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              _buildBookList(screenWidth),
              SizedBox(height: screenHeight * 0.1),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderScreen(String title, IconData icon) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 50, left: 25, right: 25, bottom: 30),
            decoration: const BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.elliptical(180, 35),
                bottomRight: Radius.elliptical(180, 35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Fitur ini akan segera hadir!',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(40),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    icon,
                    size: 100,
                    color: AppTheme.primaryBlue.withOpacity(0.3),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Coming Soon',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentlyReadingCard(double screenWidth) {
    return FutureBuilder<List<Book>>(
      future: _booksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 95,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        
        final books = snapshot.data ?? [];
        final currentlyReading = books.where((b) => b.status == 'sedang_dibaca').toList();
        
        // ✅ Jika TIDAK ADA buku yang sedang dibaca
        if (currentlyReading.isEmpty) {
          return FutureBuilder<List<Book>>(
            future: _bookService.getBooks(),
            builder: (context, snapshot) {
              final allBooks = snapshot.data ?? [];
              final hasReading = allBooks.any((b) => b.status == 'sedang_dibaca');
              
              return Container(
                height: 95,
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.orange.withOpacity(0.12), Colors.orange.withOpacity(0.22)]),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.orange.withOpacity(0.35)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.book_rounded, color: Colors.orange, size: 32),
                    SizedBox(width: screenWidth * 0.03),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Belum ada buku yang sedang dibaca', 
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.darkText)),
                          const SizedBox(height: 5),
                          Text(
                            hasReading ? 'Selesaikan buku yang sedang dibaca dulu' : 'Mulai baca dari antreanmu',
                            style: TextStyle(fontSize: screenWidth * 0.032, color: AppTheme.lightText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }
        
        // ✅ Jika ADA buku yang sedang dibaca
        final book = currentlyReading.first;
        return Container(
          height: 95,
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.orange.withOpacity(0.12), Colors.orange.withOpacity(0.22)]),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.orange.withOpacity(0.35)),
          ),
          child: Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.orange.withOpacity(0.35), Colors.orange.withOpacity(0.55)]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.book_rounded, color: Colors.orange, size: 26),
              ),
              SizedBox(width: screenWidth * 0.035),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, 
                      style: TextStyle(fontSize: screenWidth * 0.04, fontWeight: FontWeight.w700, color: AppTheme.darkText), 
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(book.author, style: TextStyle(fontSize: screenWidth * 0.032, color: AppTheme.lightText)),
                  ],
                ),
              ),
              if (book.progress > 0) 
                Text('${book.progress}%', 
                  style: TextStyle(fontSize: screenWidth * 0.035, fontWeight: FontWeight.w700, color: Colors.orange)),
              SizedBox(width: screenWidth * 0.02),
              GestureDetector(
                onTap: () => _showEditBookDialog(book),
                child: Container(
                  padding: const EdgeInsets.all(6), 
                  decoration: BoxDecoration(color: Colors.orange.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), 
                  child: Icon(Icons.edit_outlined, size: 16, color: Colors.orange)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBookList(double screenWidth) {
    return FutureBuilder<List<Book>>(
      future: _booksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(padding: EdgeInsets.only(top: 20), child: Center(child: CircularProgressIndicator()));
        }
        final books = snapshot.data ?? [];
        final filteredBooks = books.where((b) => b.status == 'sedang_dibaca' || b.status == 'selesai').toList();
        if (filteredBooks.isEmpty) {
          return Container(
            margin: EdgeInsets.only(top: screenWidth * 0.04),
            padding: EdgeInsets.symmetric(vertical: screenWidth * 0.055, horizontal: screenWidth * 0.055),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.5), borderRadius: BorderRadius.circular(16)),
            child: Center(child: Text('Belum ada buku di list bacaan', style: TextStyle(fontSize: screenWidth * 0.038, color: AppTheme.lightText))),
          );
        }
        return MediaQuery.removePadding(
          context: context, removeTop: true,
          child: ListView.builder(
            padding: EdgeInsets.only(top: screenWidth * 0.03),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredBooks.length > 4 ? 4 : filteredBooks.length,
            itemBuilder: (context, index) {
              final book = filteredBooks[index];
              return _buildBookListItem(book, isFirst: index == 0, screenWidth: screenWidth);
            },
          ),
        );
      },
    );
  }

  Widget _buildBookListItem(Book book, {bool isFirst = false, required double screenWidth}) {
    return Container(
      margin: EdgeInsets.only(top: isFirst ? 0 : screenWidth * 0.028),
      padding: EdgeInsets.symmetric(vertical: screenWidth * 0.025, horizontal: screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Row(
        children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.12), borderRadius: BorderRadius.circular(14)), child: Icon(Icons.book_rounded, color: AppTheme.primaryBlue, size: 26)),
          SizedBox(width: screenWidth * 0.035),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title, style: TextStyle(fontSize: screenWidth * 0.042, fontWeight: FontWeight.w700, color: AppTheme.darkText)),
                SizedBox(height: screenWidth * 0.006),
                Text(book.author, style: TextStyle(fontSize: screenWidth * 0.032, color: AppTheme.lightText)),
              ],
            ),
          ),
          _buildStatusBadge(book.status, screenWidth),
          SizedBox(width: screenWidth * 0.02),
          Column(
            children: [
              GestureDetector(onTap: () => _showEditBookDialog(book), child: Container(padding: EdgeInsets.all(screenWidth * 0.016), decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.edit_outlined, size: screenWidth * 0.045, color: AppTheme.primaryBlue))),
              SizedBox(height: screenWidth * 0.01),
              GestureDetector(onTap: () => _showDeleteConfirm(book), child: Container(padding: EdgeInsets.all(screenWidth * 0.016), decoration: BoxDecoration(color: AppTheme.danger.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.delete_outline_rounded, size: screenWidth * 0.045, color: AppTheme.danger))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, double screenWidth) {
    String label; IconData icon; Color color;
    switch (status) {
      case 'daftar_keinginan': label = 'Wishlist'; icon = Icons.favorite_border; color = Colors.pink; break;
      case 'antrean': label = 'Antrean'; icon = Icons.queue; color = AppTheme.primaryBlue; break;
      case 'sedang_dibaca': label = 'Dibaca'; icon = Icons.book; color = Colors.orange; break;
      case 'selesai': label = 'Selesai'; icon = Icons.check_circle; color = Colors.green; break;
      default: label = status; icon = Icons.book; color = AppTheme.primaryBlue;
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.022, vertical: screenWidth * 0.012),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(0.35))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: screenWidth * 0.035, color: color), SizedBox(width: screenWidth * 0.01), Text(label, style: TextStyle(fontSize: screenWidth * 0.03, fontWeight: FontWeight.w600, color: color))],),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 70,
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -5))], borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          GestureDetector(onTap: () => setState(() => _selectedIndex = 0), child: _buildNavItemContent(isSelected: _selectedIndex == 0, iconOutline: Icons.book_rounded, iconFilled: Icons.book, label: 'Buku')),
          GestureDetector(onTap: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const ReviewsScreen())).then((_) { if (mounted) { setState(() { _booksFuture = _bookService.getBooks(); }); } }); }, child: _buildNavItemContent(isSelected: false, iconOutline: Icons.lightbulb_outline_rounded, iconFilled: Icons.lightbulb, label: 'Review')),
          GestureDetector(onTap: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const AchievementsScreen())).then((_) { if (mounted) { setState(() { _booksFuture = _bookService.getBooks(); }); } }); }, child: _buildNavItemContent(isSelected: false, iconOutline: Icons.emoji_events_outlined, iconFilled: Icons.emoji_events, label: 'Pencapaian')),
          GestureDetector(onTap: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())); }, child: _buildNavItemContent(isSelected: false, iconOutline: Icons.person_outline_rounded, iconFilled: Icons.person, label: 'Profil')),
        ],
      ),
    );
  }

  Widget _buildNavItemContent({required bool isSelected, required IconData iconOutline, required IconData iconFilled, required String label}) {
    return Expanded(child: AnimatedContainer(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut, margin: const EdgeInsets.symmetric(horizontal: 4), decoration: BoxDecoration(color: isSelected ? AppTheme.primaryBlue.withOpacity(0.12) : Colors.transparent, borderRadius: BorderRadius.circular(18)), child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [AnimatedContainer(duration: const Duration(milliseconds: 250), padding: EdgeInsets.symmetric(horizontal: isSelected ? 12 : 8, vertical: isSelected ? 8 : 6), decoration: BoxDecoration(color: isSelected ? AppTheme.primaryBlue : Colors.transparent, borderRadius: BorderRadius.circular(14)), child: Icon(isSelected ? iconFilled : iconOutline, color: isSelected ? Colors.white : AppTheme.lightText, size: isSelected ? 24 : 22)), if (isSelected) AnimatedOpacity(opacity: 1.0, duration: const Duration(milliseconds: 250), child: Text(label, style: TextStyle(fontSize: 11, color: AppTheme.primaryBlue, fontWeight: FontWeight.w600))),],),),);
  }

  Widget _buildSmallCard({required String title, required IconData icon, required String status, required double screenWidth}) {
    return GestureDetector(
      onTap: () async {
        if (title.contains('Daftar')) { await Navigator.push(context, MaterialPageRoute(builder: (context) => const WishlistScreen())); if (mounted) { setState(() { _booksFuture = _bookService.getBooks(); }); } }
        else if (title.contains('Koleksi') || title.contains('Antrean')) { await Navigator.push(context, MaterialPageRoute(builder: (context) => const QueueScreen())); if (mounted) { setState(() { _booksFuture = _bookService.getBooks(); }); } }
      },
      child: Container(
        height: 105,
        padding: EdgeInsets.all(screenWidth * 0.04),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 18, offset: const Offset(0, 6))]),
        child: Stack(
          children: [
            Text(title, style: TextStyle(fontSize: screenWidth * 0.038, fontWeight: FontWeight.w600, color: AppTheme.darkText, height: 1.35, letterSpacing: 0.2)),
            Positioned(bottom: 12, right: 12, child: Icon(icon, size: screenWidth * 0.095, color: AppTheme.primaryBlue.withOpacity(0.12))),
          ],
        ),
      ),
    );
  }

  void _showAddBookDialog() async {
    await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddBookScreen()));
    if (mounted) { setState(() { _booksFuture = _bookService.getBooks(); }); }
  }

  void _showEditBookDialog(Book book) async {
    await Navigator.push(context, MaterialPageRoute(builder: (context) => EditBookScreen(book: book)));
    if (mounted) { setState(() { _booksFuture = _bookService.getBooks(); }); }
  }

  void _showDeleteConfirm(Book book) {
    showDialog(context: context, builder: (context) => AlertDialog(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), title: const Text('Hapus Buku?'), content: Text('Apakah kamu yakin ingin menghapus "${book.title}"?'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger), onPressed: () async { await _bookService.deleteBook(book.id); if (mounted) { Navigator.pop(context); setState(() { _booksFuture = _bookService.getBooks(); }); } }, child: const Text('Hapus', style: TextStyle(color: Colors.white))),],),);
  }
}