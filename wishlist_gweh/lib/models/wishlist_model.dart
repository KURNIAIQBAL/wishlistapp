class Wishlist {
  final String id;
  final String userId;
  final String title;
  final String category;
  final double targetAmount;
  final double currentAmount;
  final String? imagePath;
  final String? audioPath;
  final DateTime createdAt;

  Wishlist({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.targetAmount,
    required this.currentAmount,
    this.imagePath,
    this.audioPath,
    required this.createdAt,
  });

  static String _toAbsoluteUrl(String? value) {
    if (value == null || value.trim().isEmpty) return '';
    if (value.startsWith('http://') || value.startsWith('https://')) return value;
    return 'http://localhost:3000$value';
  }

  factory Wishlist.fromJson(Map<String, dynamic> json) {
    return Wishlist(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      category: json['category'] ?? 'Umum',
      targetAmount: double.parse((json['target_amount'] ?? 0).toString()),
      currentAmount: double.parse((json['current_amount'] ?? 0).toString()),
      imagePath: _toAbsoluteUrl(json['image_path'] as String? ?? json['imagePath'] as String?),
      audioPath: _toAbsoluteUrl(json['audio_path'] as String? ?? json['audioPath'] as String?),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'category': category,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'image_path': imagePath,
      'audio_path': audioPath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  double get progressPercentage {
    if (targetAmount <= 0) return 0.0;
    final progress = currentAmount / targetAmount;
    return progress > 1.0 ? 1.0 : progress;
  }
}