import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/movie_data.dart';
import '../../data/datasources/local_data_source.dart';
import '../../data/models/movie_model.dart';
import '../../data/repositories/movie_repository_impl.dart';
import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';

final localDataSourceProvider = Provider((ref) => LocalDataSource());

final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  return MovieRepositoryImpl(ref.watch(localDataSourceProvider));
});

final movieListProvider =
    AsyncNotifierProvider<MovieListNotifier, List<Movie>>(MovieListNotifier.new);

class MovieListNotifier extends AsyncNotifier<List<Movie>> {
  @override
  Future<List<Movie>> build() async {
    return await ref.watch(movieRepositoryProvider).getMovies();
  }

  Future<void> addMovie(Movie movie) async {
    await ref.read(movieRepositoryProvider).addMovie(movie);
    state = AsyncData([...state.value ?? [], movie]);
  }

  Future<void> updateMovie(Movie movie) async {
    await ref.read(movieRepositoryProvider).updateMovie(movie);
    state = AsyncData(
      (state.value ?? []).map((m) => m.id == movie.id ? movie : m).toList(),
    );
  }

  Future<void> deleteMovie(String id) async {
    await ref.read(movieRepositoryProvider).deleteMovie(id);
    state = AsyncData((state.value ?? []).where((m) => m.id != id).toList());
  }

  Future<void> markWatched(
    String id, {
    double? rating,
    String? memoryNote,
    String? seat,
  }) async {
    final movies = state.value ?? [];
    final movie = movies.firstWhere((m) => m.id == id);
    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final idUpper = movie.id.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final short = idUpper.length >= 4 ? idUpper.substring(0, 4) : idUpper;
    final ticketCode =
        'CBX-${now.year.toString().substring(2)}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$short';
    final updated = movie.copyWith(
      status: MovieStatus.watched,
      watchDate: dateStr,
      ticketCode: ticketCode,
      rating: rating,
      memoryNote: memoryNote,
      seat: seat ?? movie.seat,
      ticketConfirmed: true,
    );
    await updateMovie(updated);
  }

  Future<void> confirmTicket(String id) async {
    final movies = state.value ?? [];
    final movie = movies.where((m) => m.id == id).firstOrNull;
    if (movie == null) return;
    final now = DateTime.now();
    final idUpper = movie.id.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final short = idUpper.length >= 4 ? idUpper.substring(0, 4) : idUpper;
    final code = (movie.ticketCode != null && movie.ticketCode!.isNotEmpty)
        ? movie.ticketCode!
        : 'CBX-${now.year.toString().substring(2)}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$short';
    final updated = movie.copyWith(
      ticketConfirmed: true,
      ticketCode: code,
    );
    await updateMovie(updated);
  }

  Future<void> cancelTicket(String id) async {
    final movies = state.value ?? [];
    final movie = movies.where((m) => m.id == id).firstOrNull;
    if (movie == null) return;
    final updated = movie.copyWith(
      status: MovieStatus.watchlist,
      ticketConfirmed: false,
      seat: null,
    );
    await updateMovie(updated);
  }

  Future<void> resetAll() async {
    final repo = ref.read(movieRepositoryProvider);
    final initial =
        kInitialMoviesData.map((d) => MovieModel.fromData(d)).toList();
    await repo.saveMovies(initial);
    state = AsyncData(initial);
  }

  Future<String> exportJson() async {
    final ds = ref.read(localDataSourceProvider);
    return await ds.exportMoviesJson();
  }

  Future<void> importJson(String jsonStr) async {
    final list = jsonDecode(jsonStr) as List;
    final movies = list
        .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
        .toList();
    await ref.read(movieRepositoryProvider).saveMovies(movies);
    state = AsyncData(movies);
  }
}
