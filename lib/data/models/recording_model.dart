import 'package:equatable/equatable.dart';

/// Represents a saved audio recording stored in the local database.
class Recording extends Equatable {
  final int? id;
  final String filePath;
  final String name;
  final int durationMs;
  final DateTime createdAt;

  const Recording({
    this.id,
    required this.filePath,
    required this.name,
    required this.durationMs,
    required this.createdAt,
  });

  /// Create a [Recording] from a database row map.
  factory Recording.fromMap(Map<String, dynamic> map) {
    return Recording(
      id: map['id'] as int?,
      filePath: map['file_path'] as String,
      name: map['name'] as String,
      durationMs: map['duration_ms'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  /// Convert this [Recording] to a database row map.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'file_path': filePath,
      'name': name,
      'duration_ms': durationMs,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  /// Formatted duration string (mm:ss).
  String get formattedDuration {
    final minutes = (durationMs ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((durationMs ~/ 1000) % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  List<Object?> get props => [id, filePath, name, durationMs, createdAt];
}
