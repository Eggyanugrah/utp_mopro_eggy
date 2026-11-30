import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/movie.dart';
import '../providers/movie_provider.dart';
import '../widgets/responsive_container.dart';
import '../widgets/ticket_stub_card.dart';

class TicketsPage extends ConsumerStatefulWidget {
  const TicketsPage({super.key});

  @override
  ConsumerState<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends ConsumerState<TicketsPage> {
  String _filter = 'Semua';

  final _filters = [
    'Semua',
    'Menunggu Konfirmasi',
    'Dikonfirmasi',
    'Selesai',
  ];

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
        data: (movies) {
          // Tiket pesanan pengguna: film yang sedang dipesan (now_showing) + selesai (watched)
          final allTickets = movies
              .where((m) =>
                  m.status == MovieStatus.now_showing ||
                  m.status == MovieStatus.watched)
              .toList();

          final pendingCount = allTickets
              .where((m) =>
                  m.status == MovieStatus.now_showing && !m.ticketConfirmed)
              .length;

          final filtered = allTickets.where((m) {
            if (_filter == 'Menunggu Konfirmasi') {
              return m.status == MovieStatus.now_showing && !m.ticketConfirmed;
            }
            if (_filter == 'Dikonfirmasi') {
              return m.status == MovieStatus.now_showing && m.ticketConfirmed;
            }
            if (_filter == 'Selesai') {
              return m.status == MovieStatus.watched;
            }
            return true;
          }).toList();

          return ResponsiveContainer(
            child: CustomScrollView(
              slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('🎫', style: TextStyle(fontSize: 20)),
                          Text(
                            'Konfirmasi & Daftar Tiket',
                            style: GoogleFonts.inter(
                              color: textColor,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (pendingCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.amber.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$pendingCount Menunggu',
                                style: GoogleFonts.inter(
                                  color: AppColors.amber,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Konfirmasi tiket yang dipesan pengguna atau tandai selesai setelah penayangan.',
                        style:
                            GoogleFonts.inter(color: mutedColor, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _filters.map((f) {
                            final sel = _filter == f;
                            return GestureDetector(
                              onTap: () => setState(() => _filter = f),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: sel ? AppColors.amber : cardBg,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: sel
                                          ? AppColors.amber
                                          : borderColor),
                                ),
                                child: Text(
                                  f,
                                  style: GoogleFonts.inter(
                                    color: sel ? Colors.black : mutedColor,
                                    fontSize: 12,
                                    fontWeight: sel
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🎫', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada tiket di kategori ini',
                          style: GoogleFonts.inter(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final m = filtered[i];
                        return TicketStubCard(
                          movie: m,
                          onConfirm: () async {
                            await ref
                                .read(movieListProvider.notifier)
                                .confirmTicket(m.id);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Tiket "${m.title}" berhasil dikonfirmasi!'),
                                  backgroundColor: AppColors.statusNowShowing,
                                ),
                              );
                            }
                          },
                          onMarkCompleted: () async {
                            await ref
                                .read(movieListProvider.notifier)
                                .markWatched(m.id, rating: m.rating ?? 8.5);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Tiket "${m.title}" ditandai selesai!'),
                                ),
                              );
                            }
                          },
                          onCancel: () async {
                            await ref
                                .read(movieListProvider.notifier)
                                .cancelTicket(m.id);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Pesanan tiket "${m.title}" dibatalkan'),
                                ),
                              );
                            }
                          },
                        );
                      },
                      childCount: filtered.length,
                    ),
                  ),
                ),
            ],
          ),
          );
        },
      ),
    );
  }
}
