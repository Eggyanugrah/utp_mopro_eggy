import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/format_utils.dart';
import '../../domain/entities/movie.dart';
import '../providers/movie_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/responsive_container.dart';
import '../widgets/seat_map_widget.dart';

class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final moviesAsync = ref.watch(movieListProvider);
    final goalAsync = ref.watch(yearlyGoalProvider);

    return Scaffold(
      backgroundColor: bg,
      body: moviesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (movies) {
          final watched =
              movies.where((m) => m.status == MovieStatus.watched).toList();
          final watchlist = movies
              .where((m) =>
                  m.status == MovieStatus.watchlist ||
                  m.status == MovieStatus.now_showing)
              .toList();
          final totalHours =
              watched.fold(0, (s, m) => s + m.duration) / 60;
          final avgRating = watched.isEmpty
              ? 0.0
              : watched
                      .where((m) => m.rating != null)
                      .fold(0.0, (s, m) => s + m.rating!) /
                  watched.where((m) => m.rating != null).length;

          // Seat frequency
          final Map<String, int> seatFreq = {};
          for (final m in watched) {
            if (m.seat != null && m.seat!.isNotEmpty) {
              seatFreq[m.seat!] = (seatFreq[m.seat!] ?? 0) + 1;
            }
          }
          final favSeat = seatFreq.isEmpty
              ? null
              : (seatFreq.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value)))
                  .first
                  .key;

          // Mood DNA
          final Map<MoodType, int> moodCount = {};
          for (final m in watched) {
            moodCount[m.mood] = (moodCount[m.mood] ?? 0) + 1;
          }
          final moodSorted = moodCount.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return goalAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (e, s) => Center(child: Text('Error: $e')),
            data: (goal) {
              final progress = goal > 0 ? (watched.length / goal) : 0.0;

              return ResponsiveContainer(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Yearly goal
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('🎯',
                                  style: TextStyle(fontSize: 16)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Target Nonton ${DateTime.now().year}',
                                  style: GoogleFonts.inter(
                                    color: textColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => _editGoal(goal),
                                child: Text(
                                  'Ubah Target',
                                  style: GoogleFonts.inter(
                                    color: AppColors.amber,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '${watched.length}',
                                  style: GoogleFonts.inter(
                                    color: textColor,
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text: ' / $goal film selesai',
                                  style: GoogleFonts.inter(
                                    color: mutedColor,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress.clamp(0.0, 1.0),
                              minHeight: 8,
                              backgroundColor: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                              valueColor: AlwaysStoppedAnimation(
                                  AppColors.amber),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${(progress * 100).toStringAsFixed(0)}%',
                              style: GoogleFonts.inter(
                                  color: AppColors.amber,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // KPI cards (4 kolom di Web, 2 kolom di Mobile)
                    LayoutBuilder(
                      builder: (ctx, constraints) {
                        final cols = constraints.maxWidth >= 760 ? 4 : 2;
                        return GridView.builder(
                          itemCount: 4,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            mainAxisExtent: 98,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemBuilder: (ctx, i) {
                            final cards = [
                              _KpiCard(
                                emoji: '📋',
                                label: 'Antrean Aktif',
                                value: '${watchlist.length} film',
                                color: AppColors.moodAdrenalin,
                                isDark: isDark,
                              ),
                              _KpiCard(
                                emoji: '⏱️',
                                label: 'Jam di Layar',
                                value: '${totalHours.toStringAsFixed(1)} jam',
                                color: AppColors.moodSantai,
                                isDark: isDark,
                              ),
                              _KpiCard(
                                emoji: '⭐',
                                label: 'Rata-rata Skor',
                                value: watched.isEmpty
                                    ? '-'
                                    : '${avgRating.toStringAsFixed(1)}/10',
                                color: AppColors.moodKetawa,
                                isDark: isDark,
                              ),
                              _KpiCard(
                                emoji: '💺',
                                label: 'Kursi Favorit',
                                value: favSeat ?? '-',
                                color: AppColors.moodHoror,
                                isDark: isDark,
                              ),
                            ];
                            return cards[i];
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 14),

                    // Seat map + Mood DNA (2 kolom di Web, bertumpuk di Mobile)
                    LayoutBuilder(
                      builder: (ctx, constraints) {
                        final seatMapCard = Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text('💺',
                                      style: TextStyle(fontSize: 16)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Peta Kursi Favoritmu',
                                      style: GoogleFonts.inter(
                                        color: textColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (favSeat != null)
                                    Text(
                                      'Favorit: $favSeat',
                                      style: GoogleFonts.inter(
                                        color: AppColors.amber,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              SeatMapWidget(
                                selectedSeat: null,
                                onSeatSelected: (_) {},
                                seatFrequency: seatFreq,
                              ),
                            ],
                          ),
                        );

                        final moodDnaCard = Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DNA Mood Tontonan (Sudah Ditonton)',
                                style: GoogleFonts.inter(
                                  color: textColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 14),
                              if (moodSorted.isEmpty)
                                Text(
                                  'Belum ada data mood.',
                                  style: GoogleFonts.inter(color: mutedColor),
                                )
                              else
                                ...moodSorted.map((entry) {
                                  final mood = entry.key;
                                  final count = entry.value;
                                  final pct = watched.isEmpty
                                      ? 0.0
                                      : count / watched.length;
                                  final color = _moodColor(mood);

                                  return Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(mood.emoji,
                                                style: const TextStyle(
                                                    fontSize: 14)),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                mood.label,
                                                style: GoogleFonts.inter(
                                                    color: textColor,
                                                    fontSize: 13),
                                                overflow:
                                                    TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Text(
                                              '$count film (${(pct * 100).toStringAsFixed(0)}%)',
                                              style: GoogleFonts.inter(
                                                  color: mutedColor,
                                                  fontSize: 12),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: pct,
                                            minHeight: 8,
                                            backgroundColor: isDark
                                                ? AppColors.darkBorder
                                                : AppColors.lightBorder,
                                            valueColor:
                                                AlwaysStoppedAnimation(color),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                            ],
                          ),
                        );

                        if (constraints.maxWidth >= 800) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: seatMapCard),
                              const SizedBox(width: 14),
                              Expanded(child: moodDnaCard),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            seatMapCard,
                            const SizedBox(height: 14),
                            moodDnaCard,
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 14),

                    // Data management
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kelola Data Koleksi',
                            style: GoogleFonts.inter(
                              color: textColor,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _export,
                                  icon: const Icon(Icons.upload_outlined,
                                      size: 16),
                                  label: const Text('Export'),
                                  style: OutlinedButton.styleFrom(
                                      foregroundColor: textColor),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _import,
                                  icon: const Icon(
                                      Icons.download_outlined,
                                      size: 16),
                                  label: const Text('Import'),
                                  style: OutlinedButton.styleFrom(
                                      foregroundColor: textColor),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _reset,
                                  icon: const Icon(
                                      Icons.restore_outlined,
                                      size: 16),
                                  label: const Text('Reset'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        AppColors.rose.withOpacity(0.15),
                                    foregroundColor: AppColors.rose,
                                    elevation: 0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
              );
            },
          );
        },
      ),
    );
  }

  Color _moodColor(MoodType m) {
    switch (m) {
      case MoodType.adrenalin:
        return AppColors.moodAdrenalin;
      case MoodType.mikir:
        return AppColors.moodMikir;
      case MoodType.haru:
        return AppColors.moodHaru;
      case MoodType.santai:
        return AppColors.moodSantai;
      case MoodType.ketawa:
        return AppColors.moodKetawa;
      case MoodType.horor:
        return AppColors.moodHoror;
    }
  }

  void _editGoal(int current) {
    int val = current;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ubah Target Nonton',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: StatefulBuilder(
          builder: (ctx2, setState2) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Slider(
                value: val.toDouble(),
                min: 1,
                max: 100,
                divisions: 99,
                label: '$val film',
                activeColor: AppColors.amber,
                onChanged: (v) => setState2(() => val = v.toInt()),
              ),
              Text(
                '$val film',
                style: GoogleFonts.inter(
                    color: AppColors.amber,
                    fontWeight: FontWeight.bold,
                    fontSize: 24),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(yearlyGoalProvider.notifier).setGoal(val);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amber, foregroundColor: Colors.black),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _export() async {
    try {
      final json = await ref.read(movieListProvider.notifier).exportJson();
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Export Data',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
            content: SizedBox(
              height: 200,
              child: SingleChildScrollView(
                child: SelectableText(json,
                    style: GoogleFonts.sourceCodePro(fontSize: 10)),
              ),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export gagal: $e')),
        );
      }
    }
  }

  Future<void> _import() async {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Import Data',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          maxLines: 8,
          decoration: const InputDecoration(
              hintText: 'Paste JSON data di sini...'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref
                    .read(movieListProvider.notifier)
                    .importJson(ctrl.text.trim());
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Import berhasil!')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Import gagal: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amber, foregroundColor: Colors.black),
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  void _reset() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reset Data?',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: const Text(
            'Semua data koleksi akan dikembalikan ke data awal. Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(movieListProvider.notifier).resetAll();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data berhasil direset!')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.rose, foregroundColor: Colors.white),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final Color color;
  final bool isDark;

  const _KpiCard({
    required this.emoji,
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.inter(
                      color: mutedColor, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
