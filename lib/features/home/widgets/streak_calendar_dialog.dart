import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/learning_progress_service.dart';
import '../../auth/login_screen.dart';
import 'christmas_hero_effects.dart';

const List<String> _kCalLoraFallback = ['Georgia', 'serif'];
const List<String> _kCalInterFallback = ['Roboto', 'sans-serif'];

const List<String> _kIndonesianMonths = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> _kIndonesianShortDays = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

class StreakCalendarDialog extends StatefulWidget {
  const StreakCalendarDialog({super.key});

  @override
  State<StreakCalendarDialog> createState() => _StreakCalendarDialogState();
}

class _StreakCalendarDialogState extends State<StreakCalendarDialog> {
  final LearningProgressService _progress = LearningProgressService.instance;

  @override
  void initState() {
    super.initState();
    _progress.ensureGameProgressLoaded();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monthName = _kIndonesianMonths[(now.month - 1) % 12];

    return Dialog(
      backgroundColor: const Color(0xFF2D2722),
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              const Positioned.fill(
                child: ChristmasHeroParticles(
                  active: true,
                  showStringLights: false,
                ),
              ),
              ListenableBuilder(
                listenable: _progress,
                builder: (context, _) {
                  final isLoggedIn = _progress.isLoggedIn;
                  final streak = _progress.dailyPuzzleStreak;
                  final daysInMonth =
                      DateUtils.getDaysInMonth(now.year, now.month);
                  final firstWeekdayOffset =
                      (DateTime(now.year, now.month, 1).weekday - 1) % 7;
                  final totalCells = firstWeekdayOffset + daysInMonth;
                  final rowCount = (totalCells / 7).ceil();

                  int activeInMonth = 0;
                  for (int d = 1; d <= daysInMonth; d++) {
                    if (_progress
                        .isDateFlameLit(DateTime(now.year, now.month, d))) {
                      activeInMonth++;
                    }
                  }

                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header ringkas tanpa logo api & tanpa teks ajakan login
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Kalender Api Harian',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Lora',
                                  fontFamilyFallback: _kCalLoraFallback,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFF3ECE0),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              tooltip: 'Tutup',
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Color(0xFFCBBBA2),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Ringkasan Streak & Hari Aktif
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF241F1B)
                                .withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _StreakSummaryMetric(
                                  label: 'Streak Beruntun',
                                  value: '$streak Hari',
                                  highlightRed: isLoggedIn && streak > 0,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 28,
                                color: const Color(0xFF3A322B),
                              ),
                              Expanded(
                                child: _StreakSummaryMetric(
                                  label: 'Aktif $monthName',
                                  value: '$activeInMonth Hari',
                                  highlightRed: activeInMonth > 0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Tanggal, Bulan & Tahun sekarang (tanpa panah geser bulan)
                        Text(
                          '${now.day} $monthName ${now.year}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Lora',
                            fontFamilyFallback: _kCalLoraFallback,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF3ECE0),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Nama Hari (Sen - Min)
                        Row(
                          children: _kIndonesianShortDays
                              .map(
                                (day) => Expanded(
                                  child: Center(
                                    child: Text(
                                      day,
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback: _kCalInterFallback,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF9F917F),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 6),

                        // Grid Kalender Bulan Ini
                        Column(
                          children: List.generate(rowCount, (row) {
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: row < rowCount - 1 ? 6 : 0,
                              ),
                              child: Row(
                                children: List.generate(7, (col) {
                                  final cellIndex = row * 7 + col;
                                  final dayNumber =
                                      cellIndex - firstWeekdayOffset + 1;
                                  if (dayNumber < 1 ||
                                      dayNumber > daysInMonth) {
                                    return const Expanded(
                                      child: SizedBox(height: 44),
                                    );
                                  }

                                  final cellDate =
                                      DateTime(now.year, now.month, dayNumber);
                                  final isLit =
                                      _progress.isDateFlameLit(cellDate);
                                  final isToday = cellDate == today;
                                  final isFuture = cellDate.isAfter(today);

                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2.5,
                                      ),
                                      child: _CalendarDayCell(
                                        dayNumber: dayNumber,
                                        isLit: isLit,
                                        isToday: isToday,
                                        isFuture: isFuture,
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            );
                          }),
                        ),
                        if (!isLoggedIn) ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                final nav = Navigator.of(context);
                                nav.pop();
                                nav.push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const LoginScreen(canPopOnClose: true),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD94B38),
                                foregroundColor: const Color(0xFFFFF5EE),
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              label: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Nyalakan apimu sekarang!',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback: _kCalInterFallback,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  final int dayNumber;
  final bool isLit;
  final bool isToday;
  final bool isFuture;

  const _CalendarDayCell({
    required this.dayNumber,
    required this.isLit,
    required this.isToday,
    required this.isFuture,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor;
    if (isLit) {
      bgColor = const Color(0xFF59221B);
    } else if (isToday) {
      bgColor = const Color(0xFF3A3128);
    } else if (isFuture) {
      bgColor = const Color(0xFF241F1B).withValues(alpha: 0.85);
    } else {
      bgColor = const Color(0xFF231E1A).withValues(alpha: 0.88);
    }

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        boxShadow: isLit
            ? [
                BoxShadow(
                  color: const Color(0xFFFF4B2B).withValues(alpha: 0.24),
                  blurRadius: 8,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$dayNumber',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _kCalInterFallback,
              fontSize: 11.5,
              fontWeight:
                  isLit || isToday ? FontWeight.w700 : FontWeight.w500,
              color: isLit
                  ? const Color(0xFFFFF5EE)
                  : (isFuture
                      ? const Color(0xFF5D5347)
                      : (isToday
                          ? const Color(0xFFF3ECE0)
                          : const Color(0xFF7B7063))),
            ),
          ),
          if (isLit)
            const Icon(
              Icons.local_fire_department_rounded,
              size: 14,
              color: Color(0xFFFF5938),
            )
          else
            const SizedBox(height: 13),
        ],
      ),
    );
  }
}

class _StreakSummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final bool highlightRed;

  const _StreakSummaryMetric({
    required this.label,
    required this.value,
    required this.highlightRed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Lora',
            fontFamilyFallback: _kCalLoraFallback,
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            color: highlightRed
                ? const Color(0xFFFF7256)
                : const Color(0xFFF3ECE0),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: _kCalInterFallback,
            fontSize: 10.5,
            color: Color(0xFFB2A493),
          ),
        ),
      ],
    );
  }
}
