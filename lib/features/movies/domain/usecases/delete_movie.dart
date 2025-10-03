import '../repositories/movie_repository.dart';

class DeleteMovie {
  final MovieRepository repository;

  DeleteMovie(this.repository);

  Future<void> call(int id) async {
    await repository.deleteMovie(id);
  }
}