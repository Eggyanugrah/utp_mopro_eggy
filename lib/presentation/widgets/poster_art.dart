import 'package:flutter/material.dart';
import '../../core/utils/image_utils.dart';
import '../../domain/entities/movie.dart';

class PosterArt extends StatelessWidget {
  final Movie movie;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const PosterArt({
    super.key,
    required this.movie,
    this.width,
    this.height,
    this.borderRadius,
  });

  Color _hex(String hex) {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final poster = movie.posterUrl;
    final br = borderRadius ?? BorderRadius.circular(8);

    if (poster != null && poster.isNotEmpty) {
      return ClipRRect(
        borderRadius: br,
        child: buildAnyImageWidget(
          poster,
          width: width,
          height: height,
          fit: BoxFit.cover,
          fallback: _buildGradient(br),
        ),
      );
    }

    return _buildGradient(br);
  }

  Widget _buildGradient(BorderRadius br) {
    final c1 = movie.palette.isNotEmpty
        ? _hex(movie.palette[0])
        : const Color(0xFFF59E0B);
    final c2 = movie.palette.length > 1
        ? _hex(movie.palette[1])
        : const Color(0xFF78350F);
    final c3 = movie.palette.length > 2
        ? _hex(movie.palette[2])
        : const Color(0xFF1C1917);

    return ClipRRect(
      borderRadius: br,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [c1, c2, c3],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.07),
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              left: -15,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Text(
                  movie.mood.emoji,
                  style: TextStyle(fontSize: (height ?? 60) * 0.35),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
