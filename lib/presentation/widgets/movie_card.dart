import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/format_utils.dart';
import '../../domain/entities/movie.dart';
import 'mood_badge.dart';
import 'poster_art.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleStatus;

  const MovieCard({
    super.key,
    required this.movie,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poster
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Stack(
                children: [
                  SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: PosterArt(
                      movie: movie,
                      width: double.infinity,
                      height: 150,
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: StatusBadge(status: movie.status, compact: true),
                  ),
                  if (movie.format.isNotEmpty)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          movie.format,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: GoogleFonts.inter(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      movie.director,
                      style: GoogleFonts.inter(color: mutedColor, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            size: 11, color: mutedColor),
                        const SizedBox(width: 3),
                        Text(
                          formatDuration(movie.duration),
                          style:
                              GoogleFonts.inter(color: mutedColor, fontSize: 11),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            movie.cinema,
                            style: GoogleFonts.inter(
                                color: mutedColor, fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    MoodBadge(mood: movie.mood, compact: true),
                    const Spacer(),
                    // Admin CRUD Action Buttons
                    Row(
                      children: [
                        if (onEdit != null)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: onEdit,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.amber,
                                side: BorderSide(
                                    color: AppColors.amber.withOpacity(0.5)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 4),
                                minimumSize: const Size(0, 30),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 13),
                              label: Text(
                                'Edit',
                                style: GoogleFonts.inter(
                                    fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        if (onEdit != null && onDelete != null)
                          const SizedBox(width: 6),
                        if (onDelete != null)
                          SizedBox(
                            height: 30,
                            width: 34,
                            child: IconButton(
                              onPressed: onDelete,
                              padding: EdgeInsets.zero,
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    AppColors.rose.withOpacity(0.15),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: const Icon(Icons.delete_outline,
                                  size: 15, color: AppColors.rose),
                              tooltip: 'Hapus Film',
                            ),
                          ),
                      ],
                    ),
                    if (onToggleStatus != null) ...[
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: onToggleStatus,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.amber,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            minimumSize: const Size(0, 28),
                          ),
                          child: Text(
                            movie.status == MovieStatus.now_showing
                                ? 'Update: Tayang'
                                : 'Update Status',
                            style: GoogleFonts.inter(
                                fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
