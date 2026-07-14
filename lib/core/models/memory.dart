import 'dart:convert';

enum Mood {
  happy('Happy'),
  sad('Sad'),
  excited('Excited'),
  calm('Calm'),
  anxious('Anxious'),
  grateful('Grateful'),
  nostalgic('Nostalgic'),
  proud('Proud');

  const Mood(this.label);
  final String label;

  String get emoji {
    switch (this) {
      case Mood.happy:
        return '😊';
      case Mood.sad:
        return '😢';
      case Mood.excited:
        return '🤩';
      case Mood.calm:
        return '😌';
      case Mood.anxious:
        return '😰';
      case Mood.grateful:
        return '🥹';
      case Mood.nostalgic:
        return '🥲';
      case Mood.proud:
        return '😤';
    }
  }
}

enum MemoryCategory {
  travel('Travel'),
  family('Family'),
  milestone('Milestone'),
  friendship('Friendship'),
  nature('Nature'),
  food('Food'),
  adventure('Adventure'),
  personal('Personal');

  const MemoryCategory(this.label);
  final String label;

  String get emoji {
    switch (this) {
      case MemoryCategory.travel:
        return '✈️';
      case MemoryCategory.family:
        return '👨‍👩‍👧';
      case MemoryCategory.milestone:
        return '🏆';
      case MemoryCategory.friendship:
        return '🤝';
      case MemoryCategory.nature:
        return '🌿';
      case MemoryCategory.food:
        return '🍽️';
      case MemoryCategory.adventure:
        return '🧗';
      case MemoryCategory.personal:
        return '💭';
    }
  }
}

class Memory {
  final String id;
  final String title;
  final String notes;
  final String aiStory;
  final DateTime dateTime;
  final Mood mood;
  final MemoryCategory category;
  final String? photoBase64;
  final String locationName;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;

  const Memory({
    required this.id,
    required this.title,
    required this.notes,
    required this.aiStory,
    required this.dateTime,
    required this.mood,
    required this.category,
    this.photoBase64,
    required this.locationName,
    this.latitude,
    this.longitude,
    required this.createdAt,
  });

  Memory copyWith({
    String? id,
    String? title,
    String? notes,
    String? aiStory,
    DateTime? dateTime,
    Mood? mood,
    MemoryCategory? category,
    String? photoBase64,
    String? locationName,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
  }) {
    return Memory(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      aiStory: aiStory ?? this.aiStory,
      dateTime: dateTime ?? this.dateTime,
      mood: mood ?? this.mood,
      category: category ?? this.category,
      photoBase64: photoBase64 ?? this.photoBase64,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'aiStory': aiStory,
        'dateTime': dateTime.toIso8601String(),
        'mood': mood.name,
        'category': category.name,
        'photoBase64': photoBase64,
        'locationName': locationName,
        'latitude': latitude,
        'longitude': longitude,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Memory.fromJson(Map<String, dynamic> json) => Memory(
        id: json['id'] as String,
        title: json['title'] as String,
        notes: json['notes'] as String,
        aiStory: json['aiStory'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        mood: Mood.values.firstWhere(
          (m) => m.name == json['mood'],
          orElse: () => Mood.happy,
        ),
        category: MemoryCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => MemoryCategory.personal,
        ),
        photoBase64: json['photoBase64'] as String?,
        locationName: json['locationName'] as String,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  String toJsonString() => jsonEncode(toJson());

  factory Memory.fromJsonString(String jsonString) =>
      Memory.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
}
