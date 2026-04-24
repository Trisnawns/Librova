import 'package:flutter/material.dart';
import 'package:librova/config/app_theme.dart';
import 'package:librova/services/book_service.dart';
import 'package:librova/models/book.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final BookService _bookService = BookService();
  bool _isLoading = false;
  String _selectedStatus = 'antrean';

  final List<Map<String, dynamic>> _statusOptions = [
    {'value': 'daftar_keinginan', 'label': 'Daftar Keinginan', 'icon': Icons.favorite_border},
    {'value': 'antrean', 'label': 'Antrean Bacaan', 'icon': Icons.queue},
    {'value': 'sedang_dibaca', 'label': 'Sedang Dibaca', 'icon': Icons.book},
    {'value': 'selesai', 'label': 'Selesai', 'icon': Icons.check_circle},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  // ✅ VALIDASI: Cek apakah boleh set status 'sedang_dibaca'
  Future<bool> _canSetCurrentlyReading() async {
    if (_selectedStatus != 'sedang_dibaca') return true;
    final books = await _bookService.getBooks();
    final currentlyReading = books.where((b) => b.status == 'sedang_dibaca').toList();
    return currentlyReading.isEmpty;
  }

  // ✅ Method untuk menambah buku
  Future<void> _addBook() async {
    if (!_formKey.currentState!.validate()) return;

    // ✅ VALIDASI: Cek aturan 1 buku sedang dibaca
    final canAdd = await _canSetCurrentlyReading();
    if (!canAdd) {
      final books = await _bookService.getBooks();
      final currentBook = books.firstWhere((b) => b.status == 'sedang_dibaca');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kamu sudah sedang membaca "${currentBook.title}". Selesaikan dulu sebelum mulai buku baru.'),
            backgroundColor: AppTheme.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 5),
          ),
        );
      }
      return;
    }

    // ✅ Cek duplikat sebelum menambah buku
    final duplicate = await _bookService.findDuplicateBook(
      _titleController.text.trim(),
      _authorController.text.trim(),
    );
    if (duplicate != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Buku "${duplicate.title}" oleh ${duplicate.author} sudah ada di library kamu!'),
            backgroundColor: AppTheme.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Edit',
              textColor: Colors.white,
              onPressed: () => Navigator.pop(context),
            ),
          ),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('User belum login. Silakan login terlebih dahulu.');

      await _bookService.createBook(Book(
        id: '',
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        status: _selectedStatus,
        progress: 0,
      ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(children: [Icon(Icons.check_circle, color: Colors.white), const SizedBox(width: 10), const Text('Buku berhasil ditambahkan!')]),
            backgroundColor: AppTheme.primaryBlue,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      print('❌ Error adding book: $e');
      if (mounted) {
        String errorMessage = 'Gagal menambah buku';
        if (e.toString().contains('uuid')) {
          errorMessage = 'Format ID tidak valid.';
        } else if (e.toString().contains('Failed to fetch')) {
          errorMessage = 'Gagal terhubung ke server.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: AppTheme.danger, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded), onPressed: () => Navigator.pop(context)),
        title: const Text('Tambah Buku', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // 📘 Icon & Title
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))]),
                  child: Column(
                    children: [
                      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.add_rounded, size: 50, color: AppTheme.primaryBlue)),
                      const SizedBox(height: 15),
                      const Text('Tambah Buku Baru', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.darkText)),
                      const SizedBox(height: 8),
                      Text('Isi informasi buku yang ingin kamu tambahkan', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: AppTheme.lightText)),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // 📝 Judul Buku
                _buildSectionTitle('Judul Buku'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: 'Masukkan judul buku',
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    prefixIcon: Container(margin: const EdgeInsets.all(8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.title_rounded, color: AppTheme.primaryBlue, size: 20)),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Judul buku harus diisi';
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // ✍️ Penulis
                _buildSectionTitle('Penulis'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _authorController,
                  decoration: InputDecoration(
                    hintText: 'Masukkan nama penulis',
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    prefixIcon: Container(margin: const EdgeInsets.all(8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.person_outline_rounded, color: AppTheme.primaryBlue, size: 20)),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Penulis harus diisi';
                    return null;
                  },
                ),
                // ✅ Hint duplikat DIPINDAH ke sini (di luar TextFormField)
                Container(
                  margin: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    '💡 Sistem otomatis mendeteksi duplikat buku dengan judul dan penulis yang sama',
                    style: TextStyle(fontSize: 10, color: AppTheme.lightText.withOpacity(0.8), fontStyle: FontStyle.italic),
                  ),
                ),

                const SizedBox(height: 24),

                // 📂 Status Buku
                _buildSectionTitle('Status'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))]),
                  child: Column(
                    children: _statusOptions.map((status) {
                      final isSelected = _selectedStatus == status['value'];
                      return GestureDetector(
                        onTap: () => setState(() => _selectedStatus = status['value']),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.primaryBlue.withOpacity(0.1) : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isSelected ? AppTheme.primaryBlue : Colors.transparent, width: 2),
                          ),
                          child: Row(
                            children: [
                              Icon(status['icon'], color: isSelected ? AppTheme.primaryBlue : AppTheme.lightText, size: 24),
                              const SizedBox(width: 12),
                              Text(status['label'], style: TextStyle(fontSize: 14, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? AppTheme.primaryBlue : AppTheme.darkText)),
                              const Spacer(),
                              Icon(isSelected ? Icons.check_circle : Icons.radio_button_unchecked, color: isSelected ? AppTheme.primaryBlue : AppTheme.lightText, size: 24),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // ✅ INFO: Aturan 1 buku sedang dibaca
                if (_selectedStatus == 'sedang_dibaca')
                  Container(
                    margin: const EdgeInsets.only(top: 15),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange.withOpacity(0.3))),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: Colors.orange, size: 18),
                        const SizedBox(width: 10),
                        Expanded(child: Text('Hanya 1 buku yang boleh "Sedang Dibaca". Selesaikan buku yang sedang dibaca sebelum mulai yang baru.', style: TextStyle(fontSize: 11, color: Colors.orange.shade800))),
                      ],
                    ),
                  ),

                const SizedBox(height: 40),

                // 💾 Tombol Tambah
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _addBook,
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, elevation: 8, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                    child: _isLoading
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                        : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_rounded, size: 24), SizedBox(width: 12), Text('Tambah Buku', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))]),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.darkText));
  }
}