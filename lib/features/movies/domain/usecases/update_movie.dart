import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class UpdateMovie {
  final MovieRepository repository;

  UpdateMovie(this.repository);

  Future<Movie> call(Movie movie) async {
   return await repository.updateMovie(movie);
  }
}