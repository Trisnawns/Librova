class Book {
  final String id;                // ID unik buku (dari Supabase)
  final String title;             // Judul buku
  final String author;            // Nama penulis
  final String? coverUrl;         // URL sampul buku (bisa null)
  final String status;            // Status: wishlist/antrean/sedang_dibaca/selesai
  final int progress;             // Progress baca (0-100)
  final DateTime? dateStarted;    //Tanggal mulai
  final DateTime? dateFinished;   //Tanggal selesai
  final String? review;           // Review teks (bisa null)
  final int? rating;              // Rating 1-5 bintang (bisa null)
  final DateTime? createdAt;

    //Constructor: membuat objek Book baru
  Book({
    required this.id,
    required this.title,
    required this.author,
    this.coverUrl,
    this.status = 'antrean',  // Default status jika tidak diisi
    this.progress = 0,        // Default progress 0%
    this.dateStarted,
    this.dateFinished,
    this.review,
    this.rating,
    this.createdAt,
  });

  // Factory: mengubah data dari database (Map) menjadi objek Book
  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      coverUrl: map['cover_url'],
      status: map['status'] ?? 'antrean',
      progress: map['progress'] ?? 0,
      dateStarted: map['date_started'] != null 
          ? DateTime.parse(map['date_started']) 
          : null,
      dateFinished: map['date_finished'] != null 
          ? DateTime.parse(map['date_finished']) 
          : null,
      review: map['review'],        
      rating: map['rating'],        
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at']) 
          : null,
    );
  }

  // ✅ Convert dari Object ke JSON (untuk Supabase)
  Map<String, dynamic> toMap({bool forUpdate = false}) {
  return {
    if (forUpdate) 'id': id,
    'title': title,
    'author': author,
    'cover_url': coverUrl,
    'status': status,
    'progress': progress,
    'date_started': dateStarted?.toIso8601String(),
    'date_finished': dateFinished?.toIso8601String(),  // ✅ PASTIKAN ADA
    'review': review,
    'rating': rating,
  };
}

  // ✅ CopyWith untuk update partial
  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? coverUrl,
    String? status,
    int? progress,
    DateTime? dateStarted,
    DateTime? dateFinished,
    String? review,
    int? rating,
    DateTime? createdAt,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      coverUrl: coverUrl ?? this.coverUrl,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      dateStarted: dateStarted ?? this.dateStarted,
      dateFinished: dateFinished ?? this.dateFinished,
      review: review ?? this.review,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}