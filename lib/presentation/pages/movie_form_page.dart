import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/image_utils.dart';
import '../../domain/entities/movie.dart';
import '../providers/movie_provider.dart';
import '../widgets/seat_map_widget.dart';

class MovieFormPage extends ConsumerStatefulWidget {
  final Movie? movie; // null = add new

  const MovieFormPage({super.key, this.movie});

  @override
  ConsumerState<MovieFormPage> createState() => _MovieFormPageState();
}

class _MovieFormPageState extends ConsumerState<MovieFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _directorCtrl;
  late TextEditingController _genreCtrl;
  late TextEditingController _cinemaCtrl;
  late TextEditingController _synopsisCtrl;
  late TextEditingController _watchPlanCtrl;
  late TextEditingController _ticketPriceCtrl;
  late TextEditingController _companionsCtrl;
  late int _year;
  late int _duration;
  late MoodType _mood;
  late MovieStatus _status;
  late String _format;
  late bool _priority;
  String? _seat;
  String? _posterUrl;

  final _formats = ['2D', 'IMAX', 'Dolby Atmos', '3D', 'Streaming'];

  @override
  void initState() {
    super.initState();
    final m = widget.movie;
    _titleCtrl = TextEditingController(text: m?.title ?? '');
    _directorCtrl = TextEditingController(text: m?.director ?? '');
    _genreCtrl = TextEditingController(text: m?.genre ?? '');
    _cinemaCtrl = TextEditingController(text: m?.cinema ?? '');
    _synopsisCtrl = TextEditingController(text: m?.synopsis ?? '');
    _watchPlanCtrl = TextEditingController(text: m?.watchPlan ?? '');
    _ticketPriceCtrl = TextEditingController(
        text: m?.ticketPrice?.toString() ?? '');
    _companionsCtrl =
        TextEditingController(text: m?.companions.join(', ') ?? '');
    _year = m?.year ?? DateTime.now().year;
    _duration = m?.duration ?? 120;
    _mood = m?.mood ?? MoodType.santai;
    _status = m?.status ?? MovieStatus.watchlist;
    _format = m?.format ?? '2D';
    _priority = m?.priority ?? false;
    _seat = m?.seat;
    _posterUrl = m?.posterUrl;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _directorCtrl.dispose();
    _genreCtrl.dispose();
    _cinemaCtrl.dispose();
    _synopsisCtrl.dispose();
    _watchPlanCtrl.dispose();
    _ticketPriceCtrl.dispose();
    _companionsCtrl.dispose();
    super.dispose();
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

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        title: Text(
          widget.movie == null ? 'Tambah Film' : 'Edit Film',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster picker
              Center(
                child: GestureDetector(
                  onTap: _pickPoster,
                  child: Container(
                    width: 120,
                    height: 160,
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: _posterUrl != null
                              ? AppColors.amber
                              : borderColor,
                          width: _posterUrl != null ? 2 : 1),
                    ),
                    child: _posterUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: buildAnyImageWidget(
                              _posterUrl!,
                              width: 120,
                              height: 160,
                              fit: BoxFit.cover,
                              fallback: _posterPlaceholder(mutedColor),
                            ),
                          )
                        : _posterPlaceholder(mutedColor),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              _SectionLabel('Informasi Film', isDark),
              const SizedBox(height: 8),

              _field('Judul Film *', _titleCtrl, textColor,
                  validator: (v) =>
                      (v?.isEmpty ?? true) ? 'Judul wajib diisi' : null),
              const SizedBox(height: 10),
              _field('Sutradara *', _directorCtrl, textColor,
                  validator: (v) =>
                      (v?.isEmpty ?? true) ? 'Sutradara wajib diisi' : null),
              const SizedBox(height: 10),
              _field('Genre', _genreCtrl, textColor),
              const SizedBox(height: 10),

              // Year & Duration
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tahun',
                            style: GoogleFonts.inter(
                                color: mutedColor, fontSize: 12)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkCard
                                : AppColors.lightCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '$_year',
                                  style: GoogleFonts.inter(color: textColor),
                                ),
                              ),
                              Column(
                                children: [
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _year++),
                                    child: Icon(Icons.keyboard_arrow_up,
                                        color: mutedColor),
                                  ),
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _year--),
                                    child: Icon(Icons.keyboard_arrow_down,
                                        color: mutedColor),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Durasi (menit)',
                            style: GoogleFonts.inter(
                                color: mutedColor, fontSize: 12)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkCard
                                : AppColors.lightCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '$_duration',
                                  style: GoogleFonts.inter(color: textColor),
                                ),
                              ),
                              Column(
                                children: [
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _duration += 5),
                                    child: Icon(Icons.keyboard_arrow_up,
                                        color: mutedColor),
                                  ),
                                  GestureDetector(
                                    onTap: () => setState(
                                        () => _duration = (_duration - 5).clamp(1, 999)),
                                    child: Icon(Icons.keyboard_arrow_down,
                                        color: mutedColor),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              _SectionLabel('Mood & Status', isDark),
              const SizedBox(height: 8),

              // Mood
              Text('Mood Film',
                  style: GoogleFonts.inter(color: mutedColor, fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: MoodType.values.map((m) {
                  final sel = _mood == m;
                  return GestureDetector(
                    onTap: () => setState(() => _mood = m),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: sel ? _moodColor(m).withOpacity(0.2) : cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: sel ? _moodColor(m) : borderColor),
                      ),
                      child: Text(
                        '${m.emoji} ${m.label}',
                        style: GoogleFonts.inter(
                          color: sel ? _moodColor(m) : mutedColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 12),

              // Status
              Text('Status',
                  style: GoogleFonts.inter(color: mutedColor, fontSize: 12)),
              const SizedBox(height: 6),
              Row(
                children: MovieStatus.values.map((s) {
                  final sel = _status == s;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _status = s),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppColors.amber.withOpacity(0.15)
                              : cardBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: sel ? AppColors.amber : borderColor),
                        ),
                        child: Text(
                          s.label,
                          style: GoogleFonts.inter(
                            color: sel ? AppColors.amber : mutedColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),
              _SectionLabel('Detail Bioskop', isDark),
              const SizedBox(height: 8),

              _field('Nama Bioskop / Platform', _cinemaCtrl, textColor),
              const SizedBox(height: 10),

              // Format
              Text('Format',
                  style: GoogleFonts.inter(color: mutedColor, fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _formats.map((f) {
                  final sel = _format == f;
                  return GestureDetector(
                    onTap: () => setState(() => _format = f),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: sel
                            ? AppColors.amber.withOpacity(0.15)
                            : cardBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: sel ? AppColors.amber : borderColor),
                      ),
                      child: Text(
                        f,
                        style: GoogleFonts.inter(
                          color: sel ? AppColors.amber : mutedColor,
                          fontSize: 12,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 10),
              _field('Harga Tiket (Rp)', _ticketPriceCtrl, textColor,
                  keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              _field('Nobar dengan (pisah koma)', _companionsCtrl, textColor),

              const SizedBox(height: 10),
              // Priority toggle
              GestureDetector(
                onTap: () => setState(() => _priority = !_priority),
                child: Row(
                  children: [
                    Icon(
                      _priority
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: _priority ? AppColors.amber : mutedColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Prioritas Nobar',
                      style: GoogleFonts.inter(
                          color: textColor, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Text('(tampil di carousel atas)',
                        style: GoogleFonts.inter(
                            color: mutedColor, fontSize: 12)),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              _SectionLabel('Pilih Kursi', isDark),
              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: SeatMapWidget(
                  selectedSeat: _seat,
                  onSeatSelected: (s) => setState(() => _seat = s),
                ),
              ),

              const SizedBox(height: 16),
              _SectionLabel('Catatan', isDark),
              const SizedBox(height: 8),

              _field('Sinopsis', _synopsisCtrl, textColor, maxLines: 3),
              const SizedBox(height: 10),
              _field('Rencana Nonton', _watchPlanCtrl, textColor, maxLines: 2),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.amber,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    widget.movie == null ? 'Tambah Film' : 'Simpan Perubahan',
                    style: GoogleFonts.inter(
                        fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _posterPlaceholder(Color mutedColor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.camera_alt_outlined, color: mutedColor, size: 28),
        const SizedBox(height: 6),
        Text(
          'Tambah\nPoster',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(color: mutedColor, fontSize: 12),
        ),
      ],
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl,
    Color textColor, {
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.inter(color: mutedColor, fontSize: 12)),
        const SizedBox(height: 4),
        TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: GoogleFonts.inter(color: textColor),
          validator: validator,
          decoration: const InputDecoration(
            contentPadding:
                EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
        ),
      ],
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

  Future<void> _pickPoster() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      imageQuality: 80,
    );
    if (xFile != null) {
      final dataUrl = await xFileToDataUrl(xFile);
      if (mounted) {
        setState(() => _posterUrl = dataUrl);
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final companions = _companionsCtrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final movie = Movie(
      id: widget.movie?.id ?? const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      director: _directorCtrl.text.trim(),
      year: _year,
      genre: _genreCtrl.text.trim(),
      duration: _duration,
      mood: _mood,
      status: _status,
      format: _format,
      cinema: _cinemaCtrl.text.trim(),
      priority: _priority,
      palette: widget.movie?.palette ?? ['#F59E0B', '#78350F', '#1C1917'],
      synopsis: _synopsisCtrl.text.trim(),
      watchPlan: _watchPlanCtrl.text.trim(),
      seat: _seat,
      ticketPrice: int.tryParse(_ticketPriceCtrl.text),
      companions: companions,
      rating: widget.movie?.rating,
      memoryNote: widget.movie?.memoryNote,
      ticketCode: widget.movie?.ticketCode,
      watchDate: widget.movie?.watchDate,
      posterUrl: _posterUrl,
    );

    if (widget.movie == null) {
      await ref.read(movieListProvider.notifier).addMovie(movie);
    } else {
      await ref.read(movieListProvider.notifier).updateMovie(movie);
    }

    if (mounted) Navigator.pop(context);
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final bool isDark;

  const _SectionLabel(this.text, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        color: isDark ? AppColors.darkText : AppColors.lightText,
        fontSize: 15,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
