import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class CreateMovie {
  final MovieRepository repository;

  CreateMovie(this.repository);

  Future<Movie> call(Movie movie) async {
    return await repository.createMovie(movie);
  }
}