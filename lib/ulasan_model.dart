class UlasanModel {
  final String? id;
  final String namaUser;
  final String isiUlasan;
  final double rating;
  final DateTime createdAt;

  UlasanModel({
    this.id,
    required this.namaUser,
    required this.isiUlasan,
    required this.rating,
    required this.createdAt,
  });

  /// Kirim ke Firestore
  Map<String, dynamic> toMap() {
    return {
      'namaUser': namaUser,
      'isiUlasan': isiUlasan,
      'rating': rating,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Baca dari Firestore
  factory UlasanModel.fromMap(String id, Map<String, dynamic> map) {
    return UlasanModel(
      id: id,
      namaUser: map['namaUser'] ?? '',
      isiUlasan: map['isiUlasan'] ?? '',
      rating: (map['rating'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
