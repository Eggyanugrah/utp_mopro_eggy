import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/movie.dart';
import '../providers/movie_provider.dart';
import '../widgets/movie_card.dart';
import '../widgets/poster_art.dart';
import '../widgets/responsive_container.dart';
import 'movie_detail_page.dart';
import 'movie_form_page.dart';

class WatchlistPage extends ConsumerStatefulWidget {
  const WatchlistPage({super.key});

  @override
  ConsumerState<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends ConsumerState<WatchlistPage> {
  String _search = '';
  String _statusFilter = 'Semua Film';
  MoodType? _moodFilter;

  final _statusOptions = [
    'Semua Film',
    'Di Bioskop',
    'Antrean Nonton',
    'Sudah Ditonton',
  ];

  List<Movie> _filtered(List<Movie> all) {
    var list = all;

    // Status filter
    if (_statusFilter == 'Di Bioskop') {
      list = list.where((m) => m.status == MovieStatus.now_showing).toList();
    } else if (_statusFilter == 'Antrean Nonton') {
      list = list.where((m) => m.status == MovieStatus.watchlist).toList();
    } else if (_statusFilter == 'Sudah Ditonton') {
      list = list.where((m) => m.status == MovieStatus.watched).toList();
    }

    // Mood filter
    if (_moodFilter != null) {
      list = list.where((m) => m.mood == _moodFilter).toList();
    }

    // Search
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list
          .where((m) =>
              m.title.toLowerCase().contains(q) ||
              m.director.toLowerCase().contains(q) ||
              m.cinema.toLowerCase().contains(q))
          .toList();
    }

    return list;
  }

  List<Movie> _priority(List<Movie> all) {
    return all
        .where((m) =>
            m.priority &&
            (m.status == MovieStatus.now_showing ||
                m.status == MovieStatus.watchlist))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final moviesAsync = ref.watch(movieListProvider);
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      backgroundColor: bg,
      body: moviesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (movies) {
          final filtered = _filtered(movies);
          final priorityList = _priority(movies);

          return ResponsiveContainer(
            child: CustomScrollView(
              slivers: [
              // Admin Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: LayoutBuilder(
                    builder: (ctx, constraints) {
                      final isCompact = constraints.maxWidth < 520;
                      final titleRow = Row(
                        children: [
                          const Icon(Icons.movie_filter_rounded,
                              color: AppColors.amber, size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'List Film (Admin)',
                                  style: GoogleFonts.inter(
                                    color: textColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${movies.length} film terdaftar • Tambah, edit, update, atau hapus',
                                  style: GoogleFonts.inter(
                                      color: mutedColor, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                      final addBtn = ElevatedButton.icon(
                        onPressed: _addMovie,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Tambah Film'),
                      );
                      if (isCompact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            titleRow,
                            const SizedBox(height: 10),
                            addBtn,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: titleRow),
                          const SizedBox(width: 12),
                          addBtn,
                        ],
                      );
                    },
                  ),
                ),
              ),

              // Priority carousel
              if (priorityList.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('🔥',
                                style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'TAYANG & PRIORITAS NOBAR',
                                style: GoogleFonts.inter(
                                  color: textColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${priorityList.length} sorotan minggu ini',
                              style: GoogleFonts.inter(
                                  color: mutedColor, fontSize: 11),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 160,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: priorityList.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (ctx, i) {
                              final m = priorityList[i];
                              return _PriorityCard(
                                movie: m,
                                isDark: isDark,
                                onTap: () => _openDetail(m),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),

              // Search & filters
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LayoutBuilder(
                          builder: (ctx, constraints) {
                            final isWide = constraints.maxWidth > 720;
                            final searchField = TextField(
                              onChanged: (v) => setState(() => _search = v),
                              style: GoogleFonts.inter(color: textColor),
                              decoration: const InputDecoration(
                                hintText: 'Cari judul, sutradara, atau bioskop...',
                                prefixIcon: Icon(Icons.search, size: 18),
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                              ),
                            );
                            final statusChips = SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _statusOptions.map((opt) {
                                  final selected = _statusFilter == opt;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: GestureDetector(
                                      onTap: () =>
                                          setState(() => _statusFilter = opt),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? AppColors.amber
                                              : cardBg,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                              color: selected
                                                  ? AppColors.amber
                                                  : borderColor),
                                        ),
                                        child: Text(
                                          opt,
                                          style: GoogleFonts.inter(
                                            color: selected
                                                ? Colors.black
                                                : mutedColor,
                                            fontSize: 12,
                                            fontWeight: selected
                                                ? FontWeight.w600
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            );
                            if (isWide) {
                              return Row(
                                children: [
                                  Expanded(child: searchField),
                                  const SizedBox(width: 12),
                                  statusChips,
                                ],
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                searchField,
                                const SizedBox(height: 10),
                                statusChips,
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        // Mood filter
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Text(
                                  'MOOD:',
                                  style: GoogleFonts.inter(
                                      color: mutedColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              GestureDetector(
                                onTap: () =>
                                    setState(() => _moodFilter = null),
                                child: _MoodChip(
                                  label: 'Semua Mood',
                                  selected: _moodFilter == null,
                                  color: AppColors.amber,
                                ),
                              ),
                              ...MoodType.values.map((mood) {
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _moodFilter = mood),
                                  child: _MoodChip(
                                    label: mood.label,
                                    emoji: mood.emoji,
                                    selected: _moodFilter == mood,
                                    color: _moodColor(mood),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Movie grid
              if (filtered.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        const Text('🎬',
                            style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 12),
                        Text(
                          'Daftar tontonan kosong',
                          style: GoogleFonts.inter(
                              color: textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tambahkan film baru ke daftar bioskopmu.',
                          style: GoogleFonts.inter(
                              color: mutedColor, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _addMovie,
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Tambah Film'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 48),
                  sliver: SliverLayoutBuilder(
                    builder: (ctx, constraints) {
                      final w = constraints.crossAxisExtent;
                      final int cols = w >= 960
                          ? 4
                          : (w >= 660 ? 3 : (w >= 380 ? 2 : 1));
                      return SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisExtent: cols == 1 ? 375 : 390,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) {
                            final m = filtered[i];
                            return MovieCard(
                              movie: m,
                              onTap: () => _openDetail(m),
                              onEdit: () => _editMovie(m),
                              onDelete: () => _confirmDelete(m),
                              onToggleStatus: () => _showQuickUpdateDialog(m),
                            );
                          },
                          childCount: filtered.length,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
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

  void _openDetail(Movie m) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MovieDetailPage(movie: m)),
    );
  }

  void _addMovie() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MovieFormPage()),
    );
  }

  void _editMovie(Movie m) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MovieFormPage(movie: m)),
    );
  }

  void _confirmDelete(Movie m) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Film?',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: Text('Yakin ingin menghapus "${m.title}" dari list film?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(movieListProvider.notifier).deleteMovie(m.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"${m.title}" berhasil dihapus')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.rose, foregroundColor: Colors.white),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showQuickUpdateDialog(Movie m) {
    MovieStatus selected = m.status;
    bool priority = m.priority;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update Status Film',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: StatefulBuilder(
          builder: (ctx2, setState2) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(m.title,
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              ...MovieStatus.values.map((s) => RadioListTile<MovieStatus>(
                    title: Text(s.label, style: GoogleFonts.inter(fontSize: 13)),
                    value: s,
                    groupValue: selected,
                    activeColor: AppColors.amber,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (v) {
                      if (v != null) setState2(() => selected = v);
                    },
                  )),
              CheckboxListTile(
                title: Text('Prioritas Nobar',
                    style: GoogleFonts.inter(fontSize: 13)),
                value: priority,
                activeColor: AppColors.amber,
                contentPadding: EdgeInsets.zero,
                onChanged: (v) => setState2(() => priority = v ?? false),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(movieListProvider.notifier).updateMovie(
                    m.copyWith(status: selected, priority: priority),
                  );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amber, foregroundColor: Colors.black),
            child: const Text('Simpan Update'),
          ),
        ],
      ),
    );
  }

  void _showMarkWatchedDialog(Movie m) {
    double rating = 8.0;
    String seat = m.seat ?? '';
    String note = '';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Selesai Nonton?',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(m.title,
                style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Text('Rating (1-10):',
                style: GoogleFonts.inter(fontSize: 13)),
            StatefulBuilder(
              builder: (ctx2, setState2) => Column(
                children: [
                  Slider(
                    value: rating,
                    min: 1,
                    max: 10,
                    divisions: 18,
                    label: rating.toStringAsFixed(1),
                    activeColor: AppColors.amber,
                    onChanged: (v) => setState2(() => rating = v),
                  ),
                  Text(
                    rating.toStringAsFixed(1),
                    style: GoogleFonts.inter(
                        color: AppColors.amber,
                        fontWeight: FontWeight.bold,
                        fontSize: 20),
                  ),
                ],
              ),
            ),
            TextField(
              decoration: InputDecoration(
                  labelText: 'Nomor Kursi (opsional)',
                  hintText: m.seat ?? 'Contoh: G10'),
              onChanged: (v) => seat = v,
            ),
            const SizedBox(height: 8),
            TextField(
              decoration:
                  const InputDecoration(labelText: 'Catatan memori (opsional)'),
              onChanged: (v) => note = v,
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(movieListProvider.notifier).markWatched(
                    m.id,
                    rating: rating,
                    memoryNote: note.isEmpty ? null : note,
                    seat: seat.isEmpty ? null : seat,
                  );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amber,
                foregroundColor: Colors.black),
            child: const Text('Simpan & Cetak'),
          ),
        ],
      ),
    );
  }
}

class _MoodChip extends StatelessWidget {
  final String label;
  final String? emoji;
  final bool selected;
  final Color color;

  const _MoodChip({
    required this.label,
    this.emoji,
    required this.selected,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: selected ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected ? color : color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (emoji != null) ...[
            Text(emoji!, style: const TextStyle(fontSize: 11)),
            const SizedBox(width: 3),
          ],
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
    );
  }
}

class _PriorityCard extends StatelessWidget {
  final Movie movie;
  final bool isDark;
  final VoidCallback onTap;

  const _PriorityCard(
      {required this.movie, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 260,
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(12)),
              child: PosterArt(
                movie: movie,
                width: 70,
                height: 160,
                borderRadius: BorderRadius.zero,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.statusNowShowing.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        movie.status.label,
                        style: GoogleFonts.inter(
                          color: AppColors.statusNowShowing,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      movie.title,
                      style: GoogleFonts.inter(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${movie.cinema} • ${movie.format}',
                      style: GoogleFonts.inter(
                          color: mutedColor, fontSize: 10),
                    ),
                    if (movie.seat != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.event_seat_outlined,
                              size: 10, color: AppColors.amber),
                          const SizedBox(width: 3),
                          Text(
                            'Kursi ${movie.seat}',
                            style: GoogleFonts.inter(
                              color: AppColors.amber,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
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
