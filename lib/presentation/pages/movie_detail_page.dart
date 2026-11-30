import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/format_utils.dart';
import '../../domain/entities/movie.dart';
import '../providers/movie_provider.dart';
import '../widgets/mood_badge.dart';
import '../widgets/poster_art.dart';
import 'movie_form_page.dart';

class MovieDetailPage extends ConsumerWidget {
  final Movie movie;

  const MovieDetailPage({super.key, required this.movie});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    // Watch the latest version of this movie
    final moviesAsync = ref.watch(movieListProvider);
    final currentMovie = moviesAsync.valueOrNull
            ?.where((m) => m.id == movie.id)
            .firstOrNull ??
        movie;

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor:
                isDark ? AppColors.darkSurface : AppColors.lightSurface,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => MovieFormPage(movie: currentMovie)),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.rose),
                onPressed: () => _confirmDelete(context, ref, currentMovie),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PosterArt(
                    movie: currentMovie,
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: BorderRadius.zero,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          bg.withOpacity(0.9),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Title & badges
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        currentMovie.title,
                        style: GoogleFonts.inter(
                          color: textColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (currentMovie.priority)
                      const Padding(
                        padding: EdgeInsets.only(left: 8, top: 4),
                        child:
                            Icon(Icons.star_rounded, color: AppColors.amber),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  currentMovie.director,
                  style: GoogleFonts.inter(color: mutedColor, fontSize: 15),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    StatusBadge(status: currentMovie.status),
                    MoodBadge(mood: currentMovie.mood),
                    _InfoChip(currentMovie.format, AppColors.darkMuted, isDark),
                    _InfoChip(
                        formatDuration(currentMovie.duration),
                        AppColors.darkMuted,
                        isDark),
                  ],
                ),
                const SizedBox(height: 16),

                // Info row
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                          '📅 Tahun',
                          '${currentMovie.year}',
                          textColor,
                          mutedColor),
                      _InfoRow(
                          '🎬 Genre',
                          currentMovie.genre,
                          textColor,
                          mutedColor),
                      _InfoRow(
                          '🏢 Bioskop',
                          currentMovie.cinema,
                          textColor,
                          mutedColor),
                      if (currentMovie.seat != null)
                        _InfoRow(
                            '💺 Kursi',
                            currentMovie.seat!,
                            textColor,
                            mutedColor),
                      if (currentMovie.ticketPrice != null)
                        _InfoRow(
                            '🎟️ Harga',
                            formatRupiah(currentMovie.ticketPrice!),
                            textColor,
                            mutedColor),
                      if (currentMovie.watchDate != null)
                        _InfoRow(
                            '📅 Nonton',
                            formatDate(currentMovie.watchDate),
                            textColor,
                            mutedColor),
                      if (currentMovie.companions.isNotEmpty)
                        _InfoRow(
                            '👥 Nobar',
                            currentMovie.companions.join(', '),
                            textColor,
                            mutedColor),
                    ],
                  ),
                ),

                // Rating
                if (currentMovie.rating != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.amber.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.amber.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Text('⭐',
                            style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentMovie.rating!.toStringAsFixed(1),
                              style: GoogleFonts.inter(
                                color: AppColors.amber,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'dari 10',
                              style: GoogleFonts.inter(
                                  color: mutedColor, fontSize: 12),
                            ),
                          ],
                        ),
                        if (currentMovie.memoryNote != null &&
                            currentMovie.memoryNote!.isNotEmpty) ...[
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              '"${currentMovie.memoryNote}"',
                              style: GoogleFonts.inter(
                                color: mutedColor,
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                // Synopsis
                if (currentMovie.synopsis.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    'Sinopsis',
                    style: GoogleFonts.inter(
                      color: textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    currentMovie.synopsis,
                    style: GoogleFonts.inter(
                        color: mutedColor, fontSize: 14, height: 1.6),
                  ),
                ],

                // Watch plan
                if (currentMovie.watchPlan.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    'Rencana Nonton',
                    style: GoogleFonts.inter(
                      color: textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    currentMovie.watchPlan,
                    style: GoogleFonts.inter(
                        color: mutedColor, fontSize: 14, height: 1.6),
                  ),
                ],

                // Ticket code
                if (currentMovie.ticketCode != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    currentMovie.ticketCode!,
                    style: GoogleFonts.sourceCodePro(
                      color: mutedColor,
                      fontSize: 12,
                      letterSpacing: 2,
                    ),
                  ),
                ],

                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, WidgetRef ref, Movie m) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Film?',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: Text(
            'Film "${m.title}" akan dihapus dari daftar koleksimu.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(movieListProvider.notifier).deleteMovie(m.id);
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.rose,
                foregroundColor: Colors.white),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String text;
  final Color color;
  final bool isDark;

  const _InfoChip(this.text, this.color, this.isDark);

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            fontSize: 12),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color textColor;
  final Color mutedColor;

  const _InfoRow(this.label, this.value, this.textColor, this.mutedColor);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: GoogleFonts.inter(color: mutedColor, fontSize: 13)),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                  color: textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
