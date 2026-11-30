import '../../core/constants/movie_data.dart';
import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/movie_model.dart';

class MovieRepositoryImpl implements MovieRepository {
  final LocalDataSource _local;

  MovieRepositoryImpl(this._local);

  @override
  Future<List<Movie>> getMovies() async {
    final stored = await _local.getMovies();
    if (stored.isEmpty) {
      // Seed initial data
      final initial = kInitialMoviesData
          .map((d) => MovieModel.fromData(d))
          .toList();
      await _local.saveMovies(initial);
      await _local.setSeeded(true);
      return List<Movie>.from(initial);
    }
    return List<Movie>.from(stored);
  }

  @override
  Future<void> addMovie(Movie movie) async {
    final movies = await _local.getMovies();
    movies.add(MovieModel.fromEntity(movie));
    await _local.saveMovies(movies);
  }

  @override
  Future<void> updateMovie(Movie movie) async {
    final movies = await _local.getMovies();
    final idx = movies.indexWhere((m) => m.id == movie.id);
    if (idx != -1) {
      movies[idx] = MovieModel.fromEntity(movie);
      await _local.saveMovies(movies);
    }
  }

  @override
  Future<void> deleteMovie(String id) async {
    final movies = await _local.getMovies();
    movies.removeWhere((m) => m.id == id);
    await _local.saveMovies(movies);
  }

  @override
  Future<void> saveMovies(List<Movie> movies) async {
    await _local.saveMovies(
      movies.map((m) => MovieModel.fromEntity(m)).toList(),
    );
  }
}
