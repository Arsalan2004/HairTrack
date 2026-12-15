import 'photo_category.dart';

/// Represents a weekly hair-tracking photograph session.
class PhotoSessionModel {
  const PhotoSessionModel({
    required this.id,
    required this.date,
    required this.weekNumber,
    required this.photos,
    this.notes = '',
  });

  final String id;
  final DateTime date;
  final int weekNumber;
  final Map<PhotoCategory, String> photos;
  final String notes;

  int get photoCount => photos.length;

  bool get isComplete => photos.length == PhotoCategory.values.length;

  List<PhotoCategory> get availableCategories => PhotoCategory.values
      .where((category) => photos.containsKey(category))
      .toList();

  PhotoSessionModel copyWith({
    String? id,
    DateTime? date,
    int? weekNumber,
    Map<PhotoCategory, String>? photos,
    String? notes,
  }) {
    return PhotoSessionModel(
      id: id ?? this.id,
      date: date ?? this.date,
      weekNumber: weekNumber ?? this.weekNumber,
      photos: photos ?? this.photos,
      notes: notes ?? this.notes,
    );
  }
}
