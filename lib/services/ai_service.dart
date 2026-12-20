import 'package:supabase_flutter/supabase_flutter.dart';

class AIService {
  static const int maxQuestionLength = 500;
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String> ask(String question) async {
    final clean = question.trim();
    if (clean.isEmpty) {
      throw Exception('Pertanyaan tidak boleh kosong.');
    }
    final safeQuestion = clean.length > maxQuestionLength
        ? clean.substring(0, maxQuestionLength)
        : clean;

    final response = await _supabase.functions
        .invoke(
          'cultural-assistant',
          body: {
            'question': safeQuestion,
          },
        )
        .timeout(const Duration(seconds: 25));

    final data = response.data;

    if (data is Map && data['answer'] is String) {
      return data['answer'] as String;
    }

    throw Exception('Jawaban AI tidak ditemukan: $data');
  }
}
