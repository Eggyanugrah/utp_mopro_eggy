enum MoodType { adrenalin, mikir, haru, santai, ketawa, horor }

enum MovieStatus { now_showing, watchlist, watched }

class Movie {
  final String id;
  final String title;
  final String director;
  final int year;
  final String genre;
  final int duration;
  final MoodType mood;
  final MovieStatus status;
  final String format;
  final String cinema;
  final bool priority;
  final List<String> palette;
  final String synopsis;
  final String watchPlan;
  final String? seat;
  final int? ticketPrice;
  final List<String> companions;
  final double? rating;
  final String? memoryNote;
  final String? ticketCode;
  final String? watchDate;
  final String? posterUrl;
  final bool ticketConfirmed;

  const Movie({
    required this.id,
    required this.title,
    required this.director,
    required this.year,
    required this.genre,
    required this.duration,
    required this.mood,
    required this.status,
    required this.format,
    required this.cinema,
    required this.priority,
    required this.palette,
    required this.synopsis,
    required this.watchPlan,
    this.seat,
    this.ticketPrice,
    required this.companions,
    this.rating,
    this.memoryNote,
    this.ticketCode,
    this.watchDate,
    this.posterUrl,
    this.ticketConfirmed = false,
  });

  Movie copyWith({
    String? id,
    String? title,
    String? director,
    int? year,
    String? genre,
    int? duration,
    MoodType? mood,
    MovieStatus? status,
    String? format,
    String? cinema,
    bool? priority,
    List<String>? palette,
    String? synopsis,
    String? watchPlan,
    Object? seat = _sentinel,
    Object? ticketPrice = _sentinel,
    List<String>? companions,
    Object? rating = _sentinel,
    Object? memoryNote = _sentinel,
    Object? ticketCode = _sentinel,
    Object? watchDate = _sentinel,
    Object? posterUrl = _sentinel,
    bool? ticketConfirmed,
  }) {
    return Movie(
      id: id ?? this.id,
      title: title ?? this.title,
      director: director ?? this.director,
      year: year ?? this.year,
      genre: genre ?? this.genre,
      duration: duration ?? this.duration,
      mood: mood ?? this.mood,
      status: status ?? this.status,
      format: format ?? this.format,
      cinema: cinema ?? this.cinema,
      priority: priority ?? this.priority,
      palette: palette ?? this.palette,
      synopsis: synopsis ?? this.synopsis,
      watchPlan: watchPlan ?? this.watchPlan,
      seat: seat == _sentinel ? this.seat : seat as String?,
      ticketPrice: ticketPrice == _sentinel ? this.ticketPrice : ticketPrice as int?,
      companions: companions ?? this.companions,
      rating: rating == _sentinel ? this.rating : rating as double?,
      memoryNote: memoryNote == _sentinel ? this.memoryNote : memoryNote as String?,
      ticketCode: ticketCode == _sentinel ? this.ticketCode : ticketCode as String?,
      watchDate: watchDate == _sentinel ? this.watchDate : watchDate as String?,
      posterUrl: posterUrl == _sentinel ? this.posterUrl : posterUrl as String?,
      ticketConfirmed: ticketConfirmed ?? this.ticketConfirmed,
    );
  }

  static const _sentinel = Object();
}

extension MoodTypeX on MoodType {
  String get label {
    switch (this) {
      case MoodType.adrenalin:
        return 'Adrenalin';
      case MoodType.mikir:
        return 'Bikin Mikir';
      case MoodType.haru:
        return 'Baper & Haru';
      case MoodType.santai:
        return 'Santai';
      case MoodType.ketawa:
        return 'Ngakak';
      case MoodType.horor:
        return 'Merinding';
    }
  }

  String get emoji {
    switch (this) {
      case MoodType.adrenalin:
        return '🔥';
      case MoodType.mikir:
        return '🧠';
      case MoodType.haru:
        return '💕';
      case MoodType.santai:
        return '🌿';
      case MoodType.ketawa:
        return '😂';
      case MoodType.horor:
        return '👻';
    }
  }
}

extension MovieStatusX on MovieStatus {
  String get label {
    switch (this) {
      case MovieStatus.now_showing:
        return 'Di Bioskop';
      case MovieStatus.watchlist:
        return 'Antrean Nonton';
      case MovieStatus.watched:
        return 'Sudah Ditonton';
    }
  }
}
