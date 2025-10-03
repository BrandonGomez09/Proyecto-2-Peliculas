import '../entities/movie.dart';

abstract class MovieRepository {
  Future<List<Movie>> getMovies();
  Future<Movie> createMovie(Movie movie);
  Future<Movie> updateMovie(Movie movie);
  Future<void> deleteMovie(int id);
}