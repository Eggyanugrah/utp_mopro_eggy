import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/format_utils.dart';
import '../../domain/entities/movie.dart';
import 'poster_art.dart';

class TicketStubCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback? onConfirm;
  final VoidCallback? onMarkCompleted;
  final VoidCallback? onCancel;

  const TicketStubCard({
    super.key,
    required this.movie,
    this.onConfirm,
    this.onMarkCompleted,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c1 = movie.palette.isNotEmpty
        ? Color(int.parse(
            'FF${movie.palette[0].replaceAll('#', '')}',
            radix: 16))
        : AppColors.amber;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final bool isCompleted = movie.status == MovieStatus.watched;
    final bool isConfirmed = !isCompleted && movie.ticketConfirmed;
    final Color statusColor = isCompleted
        ? AppColors.statusWatched
        : (isConfirmed ? AppColors.statusNowShowing : AppColors.amber);
    final String statusText = isCompleted
        ? 'SELESAI DITONTON'
        : (isConfirmed ? 'DIKONFIRMASI' : 'MENUNGGU KONFIRMASI');

    final bool isNarrow = MediaQuery.sizeOf(context).width < 480;
    final double posterW = isNarrow ? 76 : 96;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (!isCompleted && !isConfirmed)
              ? AppColors.amber.withOpacity(0.5)
              : borderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: c1.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Poster strip
            ClipRRect(
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(16)),
              child: SizedBox(
                width: posterW,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PosterArt(
                      movie: movie,
                      width: posterW,
                      height: 150,
                      borderRadius: BorderRadius.zero,
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      bottom: 0,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(
                          7,
                          (i) => Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Perforation line
            CustomPaint(
              size: const Size(14, 150),
              painter: _PerforationPainter(isDark: isDark),
            ),
            // Info & Admin Actions
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            statusText,
                            style: GoogleFonts.inter(
                              color: statusColor,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        if (movie.ticketCode != null &&
                            movie.ticketCode!.isNotEmpty)
                          Text(
                            movie.ticketCode!,
                            style: GoogleFonts.sourceCodePro(
                              color: mutedColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      movie.title,
                      style: GoogleFonts.inter(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${movie.cinema} • ${movie.format}'
                      '${movie.companions.isNotEmpty ? ' • Pemesan: ${movie.companions.join(", ")}' : ''}',
                      style: GoogleFonts.inter(color: mutedColor, fontSize: 11),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        if (movie.seat != null && movie.seat!.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.event_seat_outlined,
                                  size: 12, color: AppColors.amber),
                              const SizedBox(width: 4),
                              Text(
                                'Kursi ${movie.seat!}',
                                style: GoogleFonts.inter(
                                  color: AppColors.amber,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        if (movie.ticketPrice != null && movie.ticketPrice! > 0)
                          Text(
                            formatRupiah(movie.ticketPrice!),
                            style: GoogleFonts.inter(
                              color: textColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (movie.watchDate != null &&
                            movie.watchDate!.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.calendar_today_outlined,
                                  size: 11, color: mutedColor),
                              const SizedBox(width: 4),
                              Text(
                                formatDate(movie.watchDate),
                                style: GoogleFonts.inter(
                                    color: mutedColor, fontSize: 11),
                              ),
                            ],
                          ),
                      ],
                    ),
                    if (!isCompleted) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (!isConfirmed && onConfirm != null)
                            ElevatedButton.icon(
                              onPressed: onConfirm,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.statusNowShowing,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                minimumSize: const Size(0, 32),
                              ),
                              icon: const Icon(Icons.check_circle_outline,
                                  size: 14),
                              label: Text(
                                'Konfirmasi Tiket',
                                style: GoogleFonts.inter(
                                    fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ),
                          if (isConfirmed && onMarkCompleted != null)
                            ElevatedButton.icon(
                              onPressed: onMarkCompleted,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.amber,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                minimumSize: const Size(0, 32),
                              ),
                              icon: const Icon(Icons.done_all, size: 14),
                              label: Text(
                                'Tandai Selesai',
                                style: GoogleFonts.inter(
                                    fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ),
                          if (onCancel != null)
                            OutlinedButton.icon(
                              onPressed: onCancel,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.rose,
                                side: BorderSide(
                                    color: AppColors.rose.withOpacity(0.5)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                minimumSize: const Size(0, 32),
                              ),
                              icon: const Icon(Icons.close, size: 14),
                              label: Text(
                                'Batalkan',
                                style: GoogleFonts.inter(
                                    fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ),
                        ],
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

class _PerforationPainter extends CustomPainter {
  final bool isDark;
  _PerforationPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? AppColors.darkBg : AppColors.lightBg
      ..style = PaintingStyle.fill;

    const dashH = 10.0;
    const gap = 7.0;
    var y = 0.0;
    while (y < size.height) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(2, y, size.width - 4, dashH),
          const Radius.circular(3),
        ),
        paint,
      );
      y += dashH + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
