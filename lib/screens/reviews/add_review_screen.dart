import 'package:flutter/material.dart';
import 'package:librova/config/app_theme.dart';
import 'package:librova/services/book_service.dart';
import 'package:librova/models/book.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddReviewScreen extends StatefulWidget {
  final Book book;
  final bool cameFromSelection;  // ✅ TAMBAH: true = dari SelectionScreen, false = langsung dari ReviewsScreen

  const AddReviewScreen({
    super.key, 
    required this.book,
    this.cameFromSelection = false,  // ✅ Default: false (edit flow)
  });

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reviewController = TextEditingController();
  final BookService _bookService = BookService();
  int _rating = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _reviewController.text = widget.book.review ?? '';
    _rating = widget.book.rating ?? 0;
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  //pilih buku untuk di review
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: const Text('Tambah Review', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(gradient: LinearGradient(colors: [AppTheme.primaryBlue.withOpacity(0.1), AppTheme.primaryBlue.withOpacity(0.2)]), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3))),
                child: Row(children: [
                  Container(width: 60, height: 60, decoration: BoxDecoration(gradient: LinearGradient(colors: [AppTheme.primaryBlue.withOpacity(0.3), AppTheme.primaryBlue.withOpacity(0.5)]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.book_rounded, color: AppTheme.primaryBlue, size: 30)),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.book.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.darkText), maxLines: 1, overflow: TextOverflow.ellipsis), const SizedBox(height: 4), Text(widget.book.author, style: TextStyle(fontSize: 13, color: AppTheme.lightText))])),
                ]),
              ),
              const SizedBox(height: 30),
              const Text('Berikan Rating', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.darkText)),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (index) => GestureDetector(onTap: () => setState(() => _rating = index + 1), child: AnimatedContainer(duration: const Duration(milliseconds: 200), margin: const EdgeInsets.symmetric(horizontal: 4), child: Icon(index < _rating ? Icons.star_rounded : Icons.star_border_rounded, color: index < _rating ? Colors.amber : Colors.grey.shade300, size: 45))))),
              if (_rating > 0) ...[const SizedBox(height: 8), Center(child: Text('$_rating dari 5', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primaryBlue)))],
              const SizedBox(height: 30),
              const Text('Tulis Review & Catatan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.darkText)),
              const SizedBox(height: 12),
              TextFormField(controller: _reviewController, maxLines: 8, decoration: InputDecoration(hintText: 'Bagaimana pendapatmu tentang buku ini?', hintStyle: TextStyle(color: AppTheme.lightText, fontSize: 13), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none), contentPadding: const EdgeInsets.all(16)), style: const TextStyle(fontSize: 14, color: AppTheme.darkText, height: 1.6), validator: (value) { if (value == null || value.trim().isEmpty) return 'Review tidak boleh kosong'; if (value.trim().length < 10) return 'Review minimal 10 karakter'; return null; }),
              const SizedBox(height: 30),
              Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange.withOpacity(0.3))), child: Row(children: [Icon(Icons.info_outline_rounded, color: Colors.orange, size: 20), const SizedBox(width: 10), Expanded(child: Text('Setelah review disimpan, status buku tidak dapat diubah lagi', style: TextStyle(fontSize: 12, color: Colors.orange.shade800)))])),
              const SizedBox(height: 30),
              SizedBox(width: double.infinity, height: 56, child: ElevatedButton(onPressed: _isLoading ? null : _saveReview, style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0), child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white))) : const Text('Simpan Review', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)))),
            ],
          ),
        ),
      ),
    );
  }

 //Tambah review
  Future<void> _saveReview() async {
    if (!_formKey.currentState!.validate()) return;
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Silakan berikan rating terlebih dahulu'), backgroundColor: AppTheme.danger));
      return;
    }
    setState(() => _isLoading = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('User belum login.');

      await _bookService.updateBook(widget.book.id, {
        'review': _reviewController.text.trim(),
        'rating': _rating,
        'status': 'selesai',
        'date_finished': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Row(children: [Icon(Icons.check_circle, color: Colors.white), const SizedBox(width: 10), const Text('Review berhasil disimpan!')]), backgroundColor: AppTheme.primaryBlue, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
        
        // ✅ FINAL LOGIC: Pop sesuai asal navigasi!
        if (widget.cameFromSelection) {
          // ➕ TAMBAH REVIEW: Pop 2x (tutup AddReview + Selection)
          Navigator.pop(context);           // ← 1. Tutup AddReviewScreen
          Navigator.pop(context, true);     // ← 2. Tutup SelectionScreen + kirim signal refresh
        } else {
          // ✏️ EDIT REVIEW: Pop 1x (langsung ke ReviewsScreen)
          Navigator.pop(context, true);     // ← 1. Tutup AddReviewScreen + kirim signal refresh
        }
      }
    } catch (e) {
      print('❌ Error: $e');
      if (mounted) {
        String errorMessage = 'Gagal menyimpan review: $e';
        if (e.toString().contains('Failed to fetch')) errorMessage = 'Gagal terhubung ke server.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage), backgroundColor: AppTheme.danger, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}