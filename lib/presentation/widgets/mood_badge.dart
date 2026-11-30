import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/movie.dart';

class MoodBadge extends StatelessWidget {
  final MoodType mood;
  final bool compact;

  const MoodBadge({super.key, required this.mood, this.compact = false});

  Color get _color {
    switch (mood) {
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8, vertical: compact ? 2 : 3),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(mood.emoji,
              style: TextStyle(fontSize: compact ? 10 : 12)),
          const SizedBox(width: 3),
          Text(
            mood.label,
            style: TextStyle(
              color: _color,
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final MovieStatus status;
  final bool compact;

  const StatusBadge({super.key, required this.status, this.compact = false});

  Color get _color {
    switch (status) {
      case MovieStatus.now_showing:
        return AppColors.statusNowShowing;
      case MovieStatus.watchlist:
        return AppColors.statusWatchlist;
      case MovieStatus.watched:
        return AppColors.statusWatched;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8, vertical: compact ? 2 : 3),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.4)),
      ),
      child: Text(
        status.label,
        style: GoogleFonts.inter(
          color: _color,
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
