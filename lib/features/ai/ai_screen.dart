import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services/ai_chat_cache.dart';
import '../../services/ai_service.dart';
import '../../services/learning_progress_service.dart';

class AIScreen extends StatefulWidget {
  const AIScreen({super.key});

  @override
  State<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final AIService _aiService = AIService();
  final AIChatCache _chatCache = AIChatCache.instance;
  final LearningProgressService _progress = LearningProgressService.instance;

  bool _isLoading = false;

  static const List<Map<String, dynamic>> _suggestions = [
    {
      'icon': Icons.account_balance_outlined,
      'text': 'Jelaskan Candi Borobudur',
    },
    {
      'icon': Icons.brush_outlined,
      'text': 'Dari Kapan Candi Pertama kali dibentuk?',
    },
    {
      'icon': Icons.theater_comedy_outlined,
      'text': 'Candi yang paling tua yaitu candi?',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Jika sudah ada riwayat chat di cache, otomatis gulir ke pesan terbaru saat dibuka kembali.
    if (_chatCache.hasMessages) {
      _scrollToChat(animated: false);
    }
  }

  String get _greetingText {
    final name = _progress.userName.trim();
    final firstName = (!_progress.isLoggedIn || name.isEmpty)
        ? 'Penjelajah'
        : name.split(RegExp(r'\s+')).first;
    return 'Halo, $firstName! Mau menjelajahi candi atau ingin mengetahui dari kapan si candi itu dibentuk?';
  }

  void _scrollToChat({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (animated) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
        );
      } else {
        _scrollController.jumpTo(target);
      }
    });
  }

  Future<void> _sendMessage() async {
    final question = _messageController.text.trim();

    if (question.isEmpty || _isLoading) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _chatCache.addMessage(role: 'user', text: question);
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToChat();

    try {
      final answer = await _aiService.ask(question);

      if (!mounted) {
        // Tetap simpan jawaban ke cache meski user sudah keluar saat AI sedang menjawab.
        _chatCache.addMessage(role: 'ai', text: answer);
        return;
      }

      setState(() {
        _chatCache.addMessage(role: 'ai', text: answer);
      });
      _scrollToChat();
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint('AI ERROR: $e');
        debugPrintStack(stackTrace: stackTrace);
      }

      _chatCache.addMessage(
        role: 'ai',
        text: kReleaseMode
            ? 'Maaf, Laras sedang mengalami kendala koneksi. Silakan coba beberapa saat lagi.'
            : 'Error detail:\n$e',
      );
      if (!mounted) return;

      setState(() {});
      _scrollToChat();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _scrollToChat();
      }
    }
  }

  void _handleExit() {
    FocusScope.of(context).unfocus();
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _confirmClearHistory() {
    if (!_chatCache.hasMessages) return;
    setState(() {
      _chatCache.clear();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = _chatCache.messages;
    final bool hasStartedChat = messages.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF494035),
      body: SafeArea(
        child: Column(
          children: [
            // ===================================================================
            // HEADER (1 Klik Langsung Kembali + Tombol Bersihkan Riwayat Opsional)
            // ===================================================================
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _handleExit,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: Color(0xFF363028),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Color(0xFFF5F1E8),
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Asisten AI',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF5F1E8),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Laras · Teman belajar budayamu',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: Color(0xFFC7BFB2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasStartedChat)
                    Tooltip(
                      message: 'Mulai obrolan baru',
                      child: GestureDetector(
                        onTap: _confirmClearHistory,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Color(0xFF363028),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFD8CEBE),
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ===================================================================
            // KONTEN UTAMA (AWAL vs MODE CHAT TERSIMPAN)
            // ===================================================================
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: ListView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                    children: [
                  if (!hasStartedChat) ...[
                    const Text(
                      'F · MELANJUTKAN RASA INGIN TAHU / 15',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        color: Color(0xFFC9C1B4),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Ikon Sparkle Tengah
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: const Color(0xFFC9C1AE),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_outlined,
                          size: 34,
                          color: Color(0xFF49382E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    const Text(
                      'Apa yang ingin kamu\nketahui?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontSize: 27,
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFF5F1E8),
                      ),
                    ),
                    const SizedBox(height: 22),

                    _buildLarasBubble(_greetingText),
                    const SizedBox(height: 20),

                    const Text(
                      'MULAI DARI PERTANYAAN INI',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: Color(0xFFC9C1B4),
                      ),
                    ),
                    const SizedBox(height: 12),

                    ..._suggestions.map((item) {
                      final text = item['text'] as String;
                      final icon = item['icon'] as IconData;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: const Color(0xFFC9C1AE),
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              setState(() {
                                _messageController.text = text;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    icon,
                                    size: 20,
                                    color: const Color(0xFF2B241D),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      text,
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2B241D),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 10),
                  ] else ...[
                    _buildLarasBubble(_greetingText),
                    const SizedBox(height: 12),

                    ...messages.map((message) {
                      final isUser = message['role'] == 'user';
                      final text = message['text'] ?? '';

                      if (isUser) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.78,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF342F27),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFF836D4B),
                                  width: 1,
                                ),
                              ),
                              child: SelectableText(
                                text,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13.5,
                                  height: 1.48,
                                  color: Color(0xFFF5F1E8),
                                ),
                              ),
                            ),
                          ),
                        );
                      } else {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildLarasBubble(text),
                        );
                      }
                    }),

                    if (_isLoading)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFC9C1AE),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Row(
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF342F27),
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Laras sedang berpikir...',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13.5,
                                  color: Color(0xFF2B241D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(height: 8),
                  ],

                  const Text(
                    'Pertanyaanmu',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFC9C1B4),
                    ),
                  ),
                  const SizedBox(height: 8),

                  TextField(
                    controller: _messageController,
                    enabled: !_isLoading,
                    minLines: 2,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => _sendMessage(),
                    cursorColor: const Color(0xFF342F27),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.5,
                      color: Color(0xFF2B241D),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Jelaskan Candi Borobudur',
                      hintStyle: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.5,
                        color: Color(0xFF6B6357),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFC9C1AE),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      suffixIcon: const Icon(
                        Icons.mic_none_rounded,
                        color: Color(0xFF494035),
                        size: 20,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: Color(0xFF836D4B),
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  GestureDetector(
                    onTap: _isLoading ? null : _sendMessage,
                    child: Opacity(
                      opacity: _isLoading ? 0.6 : 1.0,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: BoxDecoration(
                          color: const Color(0xFF342F27),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFF836D4B),
                            width: 1.2,
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Kirim pertanyaan',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFF5F1E8),
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                              color: Color(0xFFF5F1E8),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLarasBubble(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFC9C1AE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Laras',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF3A3128),
            ),
          ),
          const SizedBox(height: 8),
          _buildFormattedAiText(text),
        ],
      ),
    );
  }

  Widget _buildFormattedAiText(String rawText) {
    final cleanedLines = rawText.split('\n').map((line) {
      final trimmedLeft = line.trimLeft();
      if (trimmedLeft.startsWith('### ')) {
        return '**${trimmedLeft.substring(4).trim()}**';
      } else if (trimmedLeft.startsWith('## ')) {
        return '**${trimmedLeft.substring(3).trim()}**';
      } else if (trimmedLeft.startsWith('# ')) {
        return '**${trimmedLeft.substring(2).trim()}**';
      } else if (trimmedLeft.startsWith('* ') || trimmedLeft.startsWith('- ')) {
        return '• ${trimmedLeft.substring(2)}';
      }
      return line;
    }).join('\n');

    final List<TextSpan> spans = [];
    final RegExp exp = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*');
    int lastEnd = 0;

    for (final match in exp.allMatches(cleanedLines)) {
      if (match.start > lastEnd) {
        spans.add(
          TextSpan(text: cleanedLines.substring(lastEnd, match.start)),
        );
      }
      if (match.group(1) != null) {
        spans.add(
          TextSpan(
            text: match.group(1),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D1712),
            ),
          ),
        );
      } else if (match.group(2) != null) {
        spans.add(
          TextSpan(
            text: match.group(2),
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        );
      }
      lastEnd = match.end;
    }

    if (lastEnd < cleanedLines.length) {
      spans.add(
        TextSpan(
          text: cleanedLines.substring(lastEnd).replaceAll('**', ''),
        ),
      );
    }

    return SelectableText.rich(
      TextSpan(
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 13.5,
          height: 1.5,
          color: Color(0xFF2B241D),
        ),
        children: spans,
      ),
    );
  }
}
