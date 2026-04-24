import 'package:flutter/material.dart';
import 'package:librova/config/app_theme.dart';
import 'package:librova/services/book_service.dart';
import 'package:librova/models/book.dart';

class EditBookScreen extends StatefulWidget {
  final Book book;

  const EditBookScreen({super.key, required this.book});

  @override
  State<EditBookScreen> createState() => _EditBookScreenState();
}

class _EditBookScreenState extends State<EditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  final BookService _bookService = BookService();
  bool _isLoading = false;
  late String _selectedStatus;

  final List<Map<String, dynamic>> _statusOptions = [
    {'value': 'daftar_keinginan', 'label': 'Daftar Keinginan', 'icon': Icons.favorite_border},
    {'value': 'antrean', 'label': 'Antrean Bacaan', 'icon': Icons.queue},
    {'value': 'sedang_dibaca', 'label': 'Sedang Dibaca', 'icon': Icons.book},
    {'value': 'selesai', 'label': 'Selesai', 'icon': Icons.check_circle},
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book.title);
    _authorController = TextEditingController(text: widget.book.author);
    _selectedStatus = widget.book.status;
  }

  // ✅ VALIDASI: Cek apakah boleh set status 'sedang_dibaca'
  Future<bool> _canSetCurrentlyReading() async {
    // Jika bukan status 'sedang_dibaca', selalu boleh
    if (_selectedStatus != 'sedang_dibaca') return true;
    
    // Jika buku ini SUDAH sedang_dibaca, boleh update (tidak berubah)
    if (widget.book.status == 'sedang_dibaca') return true;
    
    // Cek apakah sudah ada buku LAIN yang sedang dibaca
    final books = await _bookService.getBooks();
    final currentlyReading = books.where((b) => 
      b.status == 'sedang_dibaca' && b.id != widget.book.id
    ).toList();
    
    // Jika sudah ada buku lain yang sedang dibaca, tidak boleh
    return currentlyReading.isEmpty;
  }

  Future<void> _updateBook() async {
    if (!_formKey.currentState!.validate()) return;

    // ✅ CEK 1: Jika buku sudah direview, status tidak bisa diubah
    if (widget.book.review != null && widget.book.review!.isNotEmpty) {
      if (_selectedStatus != widget.book.status) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Icon(Icons.lock_outline_rounded, color: Colors.orange, size: 28),
                const SizedBox(width: 12),
                const Text('Tidak Dapat Diubah'),
              ],
            ),
            content: const Text(
              'Buku ini sudah memiliki review. Status tidak dapat diubah setelah review disimpan.',
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
                onPressed: () => Navigator.pop(context),
                child: const Text('Mengerti', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
        return;
      }
    }

    // ✅ CEK 2: Validasi aturan "1 buku sedang dibaca"
    final canSetReading = await _canSetCurrentlyReading();
    if (!canSetReading) {
      final books = await _bookService.getBooks();
      final otherReading = books.firstWhere((b) => 
        b.status == 'sedang_dibaca' && b.id != widget.book.id
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kamu sudah sedang membaca "${otherReading.title}". Selesaikan dulu sebelum mengubah status buku ini.'),
            backgroundColor: AppTheme.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 5),
          ),
        );
      }
      return; // Batalkan update
    }

    setState(() => _isLoading = true);

// ✅ Di method _updateBook(), SEBELUM updateBook:

// Cek duplikat sebelum update (kecuali buku ini sendiri)
final duplicate = await _bookService.findDuplicateBook(
  _titleController.text.trim(),
  _authorController.text.trim(),
  excludeBookId: widget.book.id,  // ✅ Exclude buku yang sedang diedit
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
          onPressed: () {
            Navigator.pop(context);
            // Optional: navigasi ke edit screen buku duplikat
          },
        ),
      ),
    );
  }
  return; // Batalkan update
}

// ✅ Lanjut updateBook jika tidak ada duplikat...
    try {
      if (_selectedStatus == 'sedang_dibaca') {
        await _bookService.setBookAsCurrentlyReading(widget.book.id);
      } else {
        await _bookService.updateBook(widget.book.id, {
          'title': _titleController.text.trim(),
          'author': _authorController.text.trim(),
          'status': _selectedStatus,
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                const Text('Buku berhasil diupdate!'),
              ],
            ),
            backgroundColor: AppTheme.primaryBlue,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text('Gagal update buku: $e')),
              ],
            ),
            backgroundColor: AppTheme.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLocked = widget.book.review != null && widget.book.review!.isNotEmpty;

    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Buku',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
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
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.edit_rounded,
                          size: 50,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Edit Informasi Buku',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.darkText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ubah informasi buku sesuai kebutuhan',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.lightText,
                        ),
                      ),
                      
                      // ✅ Badge: Locked if reviewed
                      if (isLocked)
                        Container(
                          margin: const EdgeInsets.only(top: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.orange.withOpacity(0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock_outline_rounded, color: Colors.orange, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                'Status Terkunci',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.orange.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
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
                    prefixIcon: Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.title_rounded,
                        color: AppTheme.primaryBlue,
                        size: 20,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul buku harus diisi';
                    }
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
                    prefixIcon: Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: AppTheme.primaryBlue,
                        size: 20,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Penulis harus diisi';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // 📂 Status Buku
                _buildSectionTitle('Status'),
                const SizedBox(height: 12),

                // ✅ INFO BANNER: Jika sudah direview
                if (isLocked)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.lock_outline_rounded, color: Colors.orange, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Status terkunci karena buku sudah direview',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // ✅ INFO BANNER: Aturan 1 buku sedang dibaca
                if (_selectedStatus == 'sedang_dibaca' && !isLocked)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: AppTheme.primaryBlue, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Hanya 1 buku yang boleh "Sedang Dibaca". Selesaikan buku lain dulu jika sudah ada yang sedang dibaca.',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.primaryBlue.withOpacity(0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: _statusOptions.map((status) {
                      final isSelected = _selectedStatus == status['value'];
                      // ✅ Cek: Apakah status ini boleh diubah?
                      final isStatusLocked = isLocked && status['value'] != widget.book.status;
                      
                      return GestureDetector(
                        // ✅ Disable tap jika sudah direview dan bukan status asli
                        onTap: isStatusLocked ? null : () {
                          setState(() => _selectedStatus = status['value']);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: isStatusLocked 
                                ? Colors.grey.withOpacity(0.05)
                                : isSelected 
                                    ? AppTheme.primaryBlue.withOpacity(0.1) 
                                    : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isStatusLocked
                                  ? Colors.grey.withOpacity(0.3)
                                  : isSelected 
                                      ? AppTheme.primaryBlue 
                                      : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                status['icon'],
                                color: isStatusLocked
                                    ? Colors.grey
                                    : isSelected 
                                        ? AppTheme.primaryBlue 
                                        : AppTheme.lightText,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                status['label'],
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected 
                                      ? FontWeight.w700 
                                      : FontWeight.w500,
                                  color: isStatusLocked
                                      ? Colors.grey
                                      : isSelected 
                                          ? AppTheme.primaryBlue 
                                          : AppTheme.darkText,
                                ),
                              ),
                              const Spacer(),
                              // ✅ Tambah icon lock jika status asli dan sudah direview
                              if (isStatusLocked)
                                Icon(
                                  Icons.lock_outline_rounded,
                                  color: Colors.orange.withOpacity(0.7),
                                  size: 18,
                                )
                              else if (isSelected)
                                Icon(
                                  Icons.check_circle,
                                  color: AppTheme.primaryBlue,
                                  size: 24,
                                )
                              else
                                Icon(
                                  Icons.radio_button_unchecked,
                                  color: AppTheme.lightText,
                                  size: 24,
                                ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 40),

                // 💾 Tombol Update
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _updateBook,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save_rounded, size: 24),
                              SizedBox(width: 12),
                              Text(
                                'Update Buku',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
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
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppTheme.darkText,
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }
}