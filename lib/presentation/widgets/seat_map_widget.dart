import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class SeatMapWidget extends StatelessWidget {
  final String? selectedSeat;
  final ValueChanged<String?> onSeatSelected;
  final Map<String, int> seatFrequency;

  const SeatMapWidget({
    super.key,
    this.selectedSeat,
    required this.onSeatSelected,
    this.seatFrequency = const {},
  });

  static const rows = ['E', 'F', 'G', 'H', 'J'];
  static const cols = [7, 8, 9, 10, 11, 12];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor =
        isDark ? AppColors.darkMuted : AppColors.lightTextMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Screen
        Container(
          width: double.infinity,
          height: 6,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.amber, AppColors.rose],
            ),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        Center(
          child: Text(
            'LAYAR BIOSKOP',
            style: GoogleFonts.inter(
                color: mutedColor, fontSize: 9, letterSpacing: 2),
          ),
        ),
        const SizedBox(height: 14),
        // Grid
        ...rows.map((row) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    child: Text(
                      row,
                      style: GoogleFonts.inter(
                        color: mutedColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ...cols.map((col) {
                    final seatId = '$row$col';
                    final isSelected = selectedSeat == seatId;
                    final freq = seatFrequency[seatId] ?? 0;

                    Color seatColor;
                    if (isSelected) {
                      seatColor = AppColors.amber;
                    } else if (freq >= 2) {
                      seatColor = AppColors.amber.withOpacity(0.7);
                    } else if (freq == 1) {
                      seatColor = AppColors.amber.withOpacity(0.35);
                    } else {
                      seatColor = isDark
                          ? const Color(0xFF3F3F46)
                          : const Color(0xFFD4D4D8);
                    }

                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          onSeatSelected(isSelected ? null : seatId);
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          height: 30,
                          decoration: BoxDecoration(
                            color: seatColor,
                            borderRadius: BorderRadius.circular(4),
                            border: isSelected
                                ? Border.all(color: Colors.white, width: 1.5)
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              '$col',
                              style: GoogleFonts.inter(
                                color: isSelected
                                    ? Colors.black
                                    : (freq > 0
                                        ? Colors.black87
                                        : mutedColor),
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            )),
        if (selectedSeat != null) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.event_seat_rounded,
                  color: AppColors.amber, size: 14),
              const SizedBox(width: 6),
              Text(
                'Kursi dipilih: $selectedSeat',
                style: GoogleFonts.inter(
                    color: AppColors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => onSeatSelected(null),
                child: Text(
                  'Hapus',
                  style: GoogleFonts.inter(
                      color: AppColors.rose, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
