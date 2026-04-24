import 'package:librova/config/supabase_config.dart';
import 'package:librova/models/book.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookService {
  final _client = SupabaseConfig.client;

  // ✅ TAMBAH buku baru
  Future<Book> createBook(Book book) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('User belum login!');
    }

    final data = {
      'title': book.title,
      'author': book.author,
      'cover_url': book.coverUrl,
      'status': book.status,
      'progress': book.progress,
      'date_started': book.dateStarted?.toIso8601String(),
      'date_finished': book.dateFinished?.toIso8601String(),
      'review': book.review,
      'rating': book.rating,
      'user_id': user.id,
      'created_at': DateTime.now().toIso8601String(),
    };

    final response = await _client
        .from('books')
        .insert(data)
        .select()
        .single();

    return Book.fromMap(response);
  }

  // ✅ AMBIL semua buku user ini
  Future<List<Book>> getBooks() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('User belum login!');
    }

    final response = await _client
        .from('books')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return (response as List).map((data) => Book.fromMap(data)).toList();
  }

  // ✅ UPDATE buku
  Future<Book> updateBook(String id, Map<String, dynamic> updates) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('User belum login!');
    }

    try {
      final response = await _client
          .from('books')
          .update(updates)
          .eq('id', id)
          .eq('user_id', user.id)
          .select()
          .single();

      return Book.fromMap(response);
    } catch (e) {
      print('❌ Error updating book: $e');
      throw Exception('Gagal update buku: ${e.toString()}');
    }
  }

  // ✅ HAPUS buku
  Future<void> deleteBook(String id) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('User belum login!');
    }

    await _client
        .from('books')
        .delete()
        .eq('id', id)
        .eq('user_id', user.id);
  }

  // ✅ Update progress baca
  Future<Book> updateProgress(String id, int progress) async {
    final updates = <String, dynamic>{'progress': progress};

    if (progress >= 100) {
      updates['status'] = 'selesai';
      updates['date_finished'] = DateTime.now().toIso8601String();
    }

    return updateBook(id, updates);
  }

  // ✅ METHOD: Set buku sebagai "Sedang Dibaca" (max 1 buku)
  Future<void> setBookAsCurrentlyReading(String bookId) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('User belum login!');
    }

    final allBooks = await getBooks();
    final currentlyReading = allBooks.firstWhere(
      (b) => b.status == 'sedang_dibaca',
      orElse: () => Book(id: '', title: '', author: '', status: ''),
    );

    if (currentlyReading.id.isNotEmpty && currentlyReading.id != bookId) {
      await _client
          .from('books')
          .update({'status': 'antrean'})
          .eq('id', currentlyReading.id)
          .eq('user_id', user.id);
    }

    await _client
        .from('books')
        .update({'status': 'sedang_dibaca'})
        .eq('id', bookId)
        .eq('user_id', user.id);
  }

  // ✅ METHOD: Cek duplikat buku (SIMPEL - exact match case-insensitive)
  Future<Book?> findDuplicateBook(String title, String author, {String? excludeBookId}) async {
    final books = await getBooks();
    
    for (var book in books) {
      // ✅ Simple comparison: lowercase + trim
      if (book.title.trim().toLowerCase() == title.trim().toLowerCase() &&
          book.author.trim().toLowerCase() == author.trim().toLowerCase()) {
        // Skip jika ini buku yang sedang diedit
        if (excludeBookId != null && book.id == excludeBookId) {
          continue;
        }
        return book; // Found duplicate!
      }
    }
    return null; // No duplicate
  }

  // ✅ METHOD: Cek apakah sudah ada buku yang sedang dibaca
  Future<bool> hasCurrentlyReadingBook() async {
    final books = await getBooks();
    return books.any((b) => b.status == 'sedang_dibaca');
  }

  // ✅ METHOD: Dapatkan buku yang sedang dibaca (jika ada)
  Future<Book?> getCurrentlyReadingBook() async {
    final books = await getBooks();
    final reading = books.where((b) => b.status == 'sedang_dibaca').toList();
    return reading.isEmpty ? null : reading.first;
  }
}