import '../../domain/entities/movie.dart';

class MovieModel extends Movie {
  const MovieModel({
    required super.id,
    required super.title,
    required super.director,
    required super.year,
    required super.genre,
    required super.duration,
    required super.mood,
    required super.status,
    required super.format,
    required super.cinema,
    required super.priority,
    required super.palette,
    required super.synopsis,
    required super.watchPlan,
    super.seat,
    super.ticketPrice,
    required super.companions,
    super.rating,
    super.memoryNote,
    super.ticketCode,
    super.watchDate,
    super.posterUrl,
    super.ticketConfirmed = false,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'] as String,
      title: json['title'] as String,
      director: json['director'] as String,
      year: json['year'] as int,
      genre: json['genre'] as String,
      duration: json['duration'] as int,
      mood: MoodType.values.firstWhere(
        (e) => e.name == json['mood'],
        orElse: () => MoodType.santai,
      ),
      status: MovieStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MovieStatus.watchlist,
      ),
      format: json['format'] as String,
      cinema: json['cinema'] as String,
      priority: json['priority'] as bool? ?? false,
      palette: List<String>.from(json['palette'] as List? ?? []),
      synopsis: json['synopsis'] as String? ?? '',
      watchPlan: json['watchPlan'] as String? ?? '',
      seat: json['seat'] as String?,
      ticketPrice: json['ticketPrice'] as int?,
      companions: List<String>.from(json['companions'] as List? ?? []),
      rating: (json['rating'] as num?)?.toDouble(),
      memoryNote: json['memoryNote'] as String?,
      ticketCode: json['ticketCode'] as String?,
      watchDate: json['watchDate'] as String?,
      posterUrl: json['posterUrl'] as String?,
      ticketConfirmed: json['ticketConfirmed'] as bool? ?? false,
    );
  }

  factory MovieModel.fromEntity(Movie movie) {
    return MovieModel(
      id: movie.id,
      title: movie.title,
      director: movie.director,
      year: movie.year,
      genre: movie.genre,
      duration: movie.duration,
      mood: movie.mood,
      status: movie.status,
      format: movie.format,
      cinema: movie.cinema,
      priority: movie.priority,
      palette: movie.palette,
      synopsis: movie.synopsis,
      watchPlan: movie.watchPlan,
      seat: movie.seat,
      ticketPrice: movie.ticketPrice,
      companions: movie.companions,
      rating: movie.rating,
      memoryNote: movie.memoryNote,
      ticketCode: movie.ticketCode,
      watchDate: movie.watchDate,
      posterUrl: movie.posterUrl,
      ticketConfirmed: movie.ticketConfirmed,
    );
  }

  factory MovieModel.fromData(Map<String, dynamic> data) {
    return MovieModel(
      id: data['id'] as String,
      title: data['title'] as String,
      director: data['director'] as String,
      year: data['year'] as int,
      genre: data['genre'] as String,
      duration: data['duration'] as int,
      mood: MoodType.values.firstWhere(
        (e) => e.name == data['mood'],
        orElse: () => MoodType.santai,
      ),
      status: MovieStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => MovieStatus.watchlist,
      ),
      format: data['format'] as String,
      cinema: data['cinema'] as String,
      priority: data['priority'] as bool? ?? false,
      palette: List<String>.from(data['palette'] as List? ?? []),
      synopsis: data['synopsis'] as String? ?? '',
      watchPlan: data['watchPlan'] as String? ?? '',
      seat: data['seat'] as String?,
      ticketPrice: data['ticketPrice'] as int?,
      companions: List<String>.from(data['companions'] as List? ?? []),
      rating: (data['rating'] as num?)?.toDouble(),
      memoryNote: data['memoryNote'] as String?,
      ticketCode: data['ticketCode'] as String?,
      watchDate: data['watchDate'] as String?,
      posterUrl: data['posterUrl'] as String?,
      ticketConfirmed: data['ticketConfirmed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'director': director,
      'year': year,
      'genre': genre,
      'duration': duration,
      'mood': mood.name,
      'status': status.name,
      'format': format,
      'cinema': cinema,
      'priority': priority,
      'palette': palette,
      'synopsis': synopsis,
      'watchPlan': watchPlan,
      'seat': seat,
      'ticketPrice': ticketPrice,
      'companions': companions,
      'rating': rating,
      'memoryNote': memoryNote,
      'ticketCode': ticketCode,
      'watchDate': watchDate,
      'posterUrl': posterUrl,
      'ticketConfirmed': ticketConfirmed,
    };
  }
}
