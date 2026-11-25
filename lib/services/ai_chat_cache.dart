import 'package:flutter/foundation.dart';

/// Cache terpusat untuk menyimpan riwayat percakapan Asisten AI (Laras)
/// agar tetap tersimpan saat pengguna keluar dari halaman AI dan membukanya kembali.
class AIChatCache extends ChangeNotifier {
  AIChatCache._internal();

  static final AIChatCache instance = AIChatCache._internal();

  final List<Map<String, String>> _messages = <Map<String, String>>[];

  List<Map<String, String>> get messages => List.unmodifiable(_messages);
  bool get hasMessages => _messages.isNotEmpty;

  void addMessage({
    required String role,
    required String text,
  }) {
    _messages.add({'role': role, 'text': text});
    notifyListeners();
  }

  void clear() {
    if (_messages.isEmpty) return;
    _messages.clear();
    notifyListeners();
  }
}
