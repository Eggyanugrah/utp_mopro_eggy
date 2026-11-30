import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/movie.dart';
import '../providers/movie_provider.dart';
import '../widgets/poster_art.dart';

class MoodWheelPage extends ConsumerStatefulWidget {
  const MoodWheelPage({super.key});

  @override
  ConsumerState<MoodWheelPage> createState() => _MoodWheelPageState();
}

class _MoodWheelPageState extends ConsumerState<MoodWheelPage>
    with TickerProviderStateMixin {
  late AnimationController _spinCtrl;
  late Animation<double> _spinAnim;
  bool _isSpinning = false;
  Movie? _result;
  MoodType? _selectedMood;

  final _moodColors = {
    MoodType.adrenalin: AppColors.moodAdrenalin,
    MoodType.mikir: AppColors.moodMikir,
    MoodType.haru: AppColors.moodHaru,
    MoodType.santai: AppColors.moodSantai,
    MoodType.ketawa: AppColors.moodKetawa,
    MoodType.horor: AppColors.moodHoror,
  };

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _spinAnim = CurvedAnimation(parent: _spinCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    super.dispose();
  }

  void _spin(List<Movie> movies) async {
    if (_isSpinning) return;

    final pool = _selectedMood == null
        ? movies
            .where((m) =>
                m.status == MovieStatus.watchlist ||
                m.status == MovieStatus.now_showing)
            .toList()
        : movies
            .where((m) =>
                m.mood == _selectedMood &&
                (m.status == MovieStatus.watchlist ||
                    m.status == MovieStatus.now_showing))
            .toList();

    if (pool.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada film yang sesuai!')),
      );
      return;
    }

    setState(() {
      _isSpinning = true;
      _result = null;
    });

    final random = Random();
    final turns = 5 + random.nextDouble() * 5;
    _spinCtrl.reset();
    _spinAnim = Tween<double>(begin: 0, end: turns * 2 * pi).animate(
      CurvedAnimation(parent: _spinCtrl, curve: Curves.easeOut),
    );
    await _spinCtrl.forward();

    final picked = pool[random.nextInt(pool.length)];
    setState(() {
      _isSpinning = false;
      _result = picked;
    });
  }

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

    return Scaffold(
      backgroundColor: bg,
      body: moviesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (movies) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Text(
                '🎲 Putar Film',
                style: GoogleFonts.inter(
                  color: textColor,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Bingung mau nonton apa? Biarkan roda memilihkan!',
                style: GoogleFonts.inter(color: mutedColor, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              // Mood filter
              Text(
                'Filter Mood (opsional)',
                style: GoogleFonts.inter(
                    color: mutedColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _MoodChip(
                    emoji: '🎲',
                    label: 'Acak',
                    selected: _selectedMood == null,
                    color: AppColors.amber,
                    onTap: () => setState(() => _selectedMood = null),
                  ),
                  ...MoodType.values.map((m) => _MoodChip(
                        emoji: m.emoji,
                        label: m.label,
                        selected: _selectedMood == m,
                        color: _moodColors[m]!,
                        onTap: () => setState(() => _selectedMood = m),
                      )),
                ],
              ),
              const SizedBox(height: 40),

              // Wheel
              AnimatedBuilder(
                animation: _spinAnim,
                builder: (ctx, child) {
                  return Transform.rotate(
                    angle: _spinAnim.value,
                    child: child,
                  );
                },
                child: _WheelWidget(
                  colors: _moodColors.values.toList(),
                  emojis: MoodType.values.map((m) => m.emoji).toList(),
                ),
              ),
              const SizedBox(height: 10),
              // Pointer
              const Icon(Icons.arrow_drop_down,
                  color: AppColors.amber, size: 40),
              const SizedBox(height: 30),

              // Spin button
              ElevatedButton.icon(
                onPressed:
                    _isSpinning ? null : () => _spin(movies),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.amber,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: Icon(_isSpinning ? Icons.hourglass_bottom : Icons.shuffle,
                    size: 20),
                label: Text(
                  _isSpinning ? 'Memutar...' : '🎬 Putar Roda Film!',
                  style: GoogleFonts.inter(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),

              // Result
              if (_result != null) ...[
                const SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.amber.withOpacity(0.4)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.amber.withOpacity(0.1),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: PosterArt(
                          movie: _result!,
                          width: 80,
                          height: 110,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.amber.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '🎯 FILM PILIHANMU!',
                                style: GoogleFonts.inter(
                                  color: AppColors.amber,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _result!.title,
                              style: GoogleFonts.inter(
                                color: textColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _result!.director,
                              style: GoogleFonts.inter(
                                  color: mutedColor, fontSize: 13),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${_result!.mood.emoji} ${_result!.mood.label} • ${_result!.cinema}',
                              style: GoogleFonts.inter(
                                  color: mutedColor, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _WheelWidget extends StatelessWidget {
  final List<Color> colors;
  final List<String> emojis;

  const _WheelWidget({required this.colors, required this.emojis});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(240, 240),
      painter: _WheelPainter(colors: colors, emojis: emojis),
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<Color> colors;
  final List<String> emojis;

  _WheelPainter({required this.colors, required this.emojis});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final sliceAngle = 2 * pi / colors.length;

    for (int i = 0; i < colors.length; i++) {
      final startAngle = i * sliceAngle - pi / 2;
      final paint = Paint()..color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sliceAngle,
        true,
        paint,
      );
      // Divider
      final divPaint = Paint()
        ..color = Colors.black.withOpacity(0.3)
        ..strokeWidth = 2;
      canvas.drawLine(
        center,
        Offset(
          center.dx + radius * cos(startAngle),
          center.dy + radius * sin(startAngle),
        ),
        divPaint,
      );
    }

    // Center circle
    canvas.drawCircle(
        center, 20, Paint()..color = AppColors.darkCard);
    canvas.drawCircle(
        center, 20, Paint()..color = AppColors.amber..style = PaintingStyle.stroke..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MoodChip extends StatelessWidget {
  final String emoji;
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _MoodChip({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : color.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                color: selected ? Colors.black : color,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
