import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/memory.dart';

class GeminiService {
  static const String _apiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  static bool get isMockMode => _apiKey.isEmpty;

  static Future<String> generateStory({
    required String title,
    required String notes,
    required Mood mood,
    required MemoryCategory category,
    required String locationName,
    required DateTime dateTime,
  }) async {
    if (isMockMode) {
      return _generateMockStory(
        title: title,
        notes: notes,
        mood: mood,
        locationName: locationName,
        dateTime: dateTime,
      );
    }
    return _generateRealStory(
      title: title,
      notes: notes,
      mood: mood,
      category: category,
      locationName: locationName,
      dateTime: dateTime,
    );
  }

  static String _generateMockStory({
    required String title,
    required String notes,
    required Mood mood,
    required String locationName,
    required DateTime dateTime,
  }) {
    final year = dateTime.year;
    final monthName = _monthName(dateTime.month);
    final location = locationName.isNotEmpty ? locationName : 'an undisclosed place';

    return '''Chapter: $title

It was $monthName $year, and the world felt different that day. In $location, something shifted — quietly, but unmistakably.

${notes.isNotEmpty ? '"$notes"\n\nThose were the words. Simple, honest, true.' : 'Some moments resist description. They exist in the space between what we say and what we mean.'}

The ${mood.label.toLowerCase()} feeling that settled in that moment wasn't accidental. It was the accumulation of everything that came before — every small choice, every quiet morning, every road taken or avoided. This was one of those rare flashes of clarity when life pauses long enough to be seen.

Years from now, this chapter will remain. Not as a perfect memory, but as a true one. And truth, more than beauty, is what endures.

— A moment worth remembering.''';
  }

  static Future<String> _generateRealStory({
    required String title,
    required String notes,
    required Mood mood,
    required MemoryCategory category,
    required String locationName,
    required DateTime dateTime,
  }) async {
    const endpoint =
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent';

    final prompt = '''
You are a cinematic documentary narrator. Write a short, emotional, first-person documentary-style story (3-4 paragraphs) based on this memory:

Title: $title
Location: $locationName
Date: ${dateTime.day}/${dateTime.month}/${dateTime.year}
Mood: ${mood.label}
Category: ${category.label}
Personal notes: $notes

Write in a reflective, cinematic tone — like a chapter from a personal documentary. Do not use bullet points. Make it feel genuine and emotionally resonant. Start with "Chapter: $title".
''';

    try {
      final response = await http.post(
        Uri.parse('$endpoint?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.9,
            'maxOutputTokens': 512,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final candidates = data['candidates'] as List<dynamic>;
        if (candidates.isNotEmpty) {
          final content = candidates[0]['content'] as Map<String, dynamic>;
          final parts = content['parts'] as List<dynamic>;
          if (parts.isNotEmpty) {
            return parts[0]['text'] as String;
          }
        }
      }
      return _generateMockStory(
        title: title,
        notes: notes,
        mood: mood,
        locationName: locationName,
        dateTime: dateTime,
      );
    } catch (e) {
      return _generateMockStory(
        title: title,
        notes: notes,
        mood: mood,
        locationName: locationName,
        dateTime: dateTime,
      );
    }
  }

  static String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}
