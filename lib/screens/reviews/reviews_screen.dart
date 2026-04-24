import 'package:flutter/material.dart';
import 'package:librova/config/app_theme.dart';
import 'package:librova/services/book_service.dart';
import 'package:librova/models/book.dart';
import 'add_review_screen.dart';
import 'package:librova/screens/achievements/achievements_screen.dart';
import 'package:librova/screens/profile/profile_screen.dart';
import 'package:librova/screens/home/home_screen.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  final BookService _bookService = BookService();
  late Future<List<Book>> _finishedBooksFuture;

  @override
  void initState() {
    super.initState();
    _finishedBooksFuture = _getFinishedBooks();
  }

  Future<List<Book>> _getFinishedBooks() async {
    final allBooks = await _bookService.getBooks();
    return allBooks.where((b) => b.status == 'selesai').toList();
  }

  //pilih buku untuk di review
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: Column(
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
                const Text('Review Buku', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Text('Tuliskan catatan berharga.', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
                const SizedBox(height: 25),
                
                // ✅ TOMBOL "TULIS REVIEW BARU"
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AddReviewSelectionScreen()),
                    ).then((refresh) {  // ← 1. Terima return value
                      if (refresh == true && mounted) {  // ← 2. Kalau true, refresh!
                        setState(() {
                          _finishedBooksFuture = _getFinishedBooks();
                        });
                      }
                    });
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.edit_note_rounded, color: Colors.white, size: 35),
                        const SizedBox(height: 8),
                        const Text('Tulis Review Baru', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Book>>(
              future: _finishedBooksFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final books = snapshot.data ?? [];
                final reviewedBooks = books.where((b) => b.review != null && b.review!.isNotEmpty).toList();
                if (reviewedBooks.isEmpty) {
                  return _buildEmptyState();
                }
                return RefreshIndicator(
                  onRefresh: () => _getFinishedBooks(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: reviewedBooks.length,
                    itemBuilder: (context, index) {
                      return _buildReviewCard(reviewedBooks[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.book_outlined, size: 100, color: AppTheme.primaryBlue.withOpacity(0.3)),
          const SizedBox(height: 20),
          const Text('Belum ada review', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          Text('Mulai tulis review untuk buku yang sudah selesai', style: TextStyle(fontSize: 14, color: AppTheme.lightText), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  //ini bagian list review
  Widget _buildReviewCard(Book book) {
    final rating = book.rating ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.darkText)),
                    const SizedBox(height: 4),
                    Text(book.author, style: TextStyle(fontSize: 13, color: AppTheme.lightText)),
                  ],
                ),
              ),
              // ✅ EDIT BUTTON - Tambah cameFromSelection: false
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddReviewScreen(
                        book: book,
                        cameFromSelection: false,  // ✅ Edit flow → pop 1x
                      ),
                    ),
                  ).then((refresh) {
                    if (refresh == true && mounted) {
                      setState(() {
                        _finishedBooksFuture = _getFinishedBooks();
                      });
                    }
                  });
                },
                child: Icon(Icons.edit_outlined, color: AppTheme.primaryBlue.withOpacity(0.6), size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(5, (index) {
              return Icon(
                index < rating ? Icons.star_rounded : Icons.star_border_rounded,
                color: index < rating ? Colors.amber : Colors.grey.shade300,
                size: 18,
              );
            }),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.bgCream,
              borderRadius: BorderRadius.circular(12),
              border: Border(left: BorderSide(color: AppTheme.primaryBlue.withOpacity(0.4), width: 3)),
            ),
            child: Text('"${book.review}"', style: const TextStyle(fontSize: 13, color: AppTheme.darkText, height: 1.6, fontStyle: FontStyle.italic)),
          ),
          const SizedBox(height: 12),
          if (book.coverUrl != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: const Text('Self Improvement', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.primaryBlue)),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -5))],
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: _buildNavItemContent(isSelected: false, iconOutline: Icons.book_rounded, iconFilled: Icons.book, label: 'Buku'),
          ),
          GestureDetector(
            onTap: () {},
            child: _buildNavItemContent(isSelected: true, iconOutline: Icons.lightbulb_outline_rounded, iconFilled: Icons.lightbulb, label: 'Review'),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AchievementsScreen())).then((_) { if (mounted) { setState(() { _finishedBooksFuture = _getFinishedBooks(); }); } });
            },
            child: _buildNavItemContent(isSelected: false, iconOutline: Icons.emoji_events_outlined, iconFilled: Icons.emoji_events, label: 'Pencapaian'),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())).then((_) { if (mounted) { setState(() { _finishedBooksFuture = _getFinishedBooks(); }); } });
            },
            child: _buildNavItemContent(isSelected: false, iconOutline: Icons.person_outline_rounded, iconFilled: Icons.person, label: 'Profil'),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItemContent({required bool isSelected, required IconData iconOutline, required IconData iconFilled, required String label}) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: EdgeInsets.symmetric(horizontal: isSelected ? 12 : 8, vertical: isSelected ? 8 : 6),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(isSelected ? iconFilled : iconOutline, color: isSelected ? Colors.white : AppTheme.lightText, size: isSelected ? 24 : 22),
            ),
            if (isSelected)
              AnimatedOpacity(
                opacity: 1.0,
                duration: const Duration(milliseconds: 250),
                child: Text(label, style: TextStyle(fontSize: 11, color: AppTheme.primaryBlue, fontWeight: FontWeight.w600)),
              ),
          ],
        ),
      ),
    );
  }
}

// ✅ ADD REVIEW SELECTION SCREEN - Propagate signal ke ReviewsScreen!
class AddReviewSelectionScreen extends StatelessWidget {
  const AddReviewSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: const Text('Pilih Buku', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Book>>(
        future: BookService().getBooks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final books = (snapshot.data ?? []).where((b) => b.status == 'selesai').toList();
          if (books.isEmpty) {
            return const Center(child: Text('Belum ada buku yang selesai dibaca'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              final hasReview = book.review != null && book.review!.isNotEmpty;
              return GestureDetector(
                onTap: () {
                  // ✅ FIX: Propagate signal ke ReviewsScreen!
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddReviewScreen(
                        book: book,
                        cameFromSelection: true,  // ✅ Tambah review flow → pop 2x
                      ),
                    ),
                  ).then((refresh) {  // ← 1. Terima signal dari AddReviewScreen
                    if (refresh == true) {  // ← 2. Kalau true...
                      Navigator.pop(context, true);  // ← 3. Propagate ke ReviewsScreen!
                    }
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [AppTheme.primaryBlue.withOpacity(0.2), AppTheme.primaryBlue.withOpacity(0.4)]),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.book_rounded, color: AppTheme.primaryBlue, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(book.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.darkText)),
                            const SizedBox(height: 4),
                            Text(book.author, style: TextStyle(fontSize: 12, color: AppTheme.lightText)),
                          ],
                        ),
                      ),
                      if (hasReview)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: const Text('Edit', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.orange)),
                        ),
                      if (!hasReview)
                        const Icon(Icons.chevron_right, color: AppTheme.lightText),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}