import 'dart:typed_data';

class Run {
  const Run({
    this.id,
    required this.runWhere,
    required this.runPerson,
    required this.runDistance,
    String runImageUrl = '',
    String? imagePath,
    this.imageUrl = '',
    this.imageBytes,
  }) : imagePath = imagePath ?? runImageUrl;

  final String? id;
  final String runWhere;
  final String runPerson;
  final int runDistance;

  /// Storage object path persisted in the assignment's `runImageUrl` column.
  /// The bucket is private, so this is not a public URL.
  final String imagePath;

  /// Short-lived signed URL used only to display the private object.
  final String imageUrl;

  /// Used by the local demo repository to preview a selected image.
  final Uint8List? imageBytes;

  /// Compatibility accessor for the assignment's existing database column.
  String get runImageUrl => imagePath;

  factory Run.fromJson(Map<String, dynamic> json) {
    return Run(
      id: json['id']?.toString(),
      runWhere: json['runWhere'] as String? ?? '',
      runPerson: json['runPerson'] as String? ?? '',
      runDistance: (json['runDistance'] as num?)?.toInt() ?? 0,
      imagePath: json['runImageUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'runWhere': runWhere,
        'runPerson': runPerson,
        'runDistance': runDistance,
        'runImageUrl': imagePath,
      };

  Run copyWith({
    String? id,
    String? runWhere,
    String? runPerson,
    int? runDistance,
    String? runImageUrl,
    String? imagePath,
    String? imageUrl,
    Uint8List? imageBytes,
  }) {
    return Run(
      id: id ?? this.id,
      runWhere: runWhere ?? this.runWhere,
      runPerson: runPerson ?? this.runPerson,
      runDistance: runDistance ?? this.runDistance,
      imagePath: imagePath ?? runImageUrl ?? this.imagePath,
      imageUrl: imageUrl ?? this.imageUrl,
      imageBytes: imageBytes ?? this.imageBytes,
    );
  }
}
