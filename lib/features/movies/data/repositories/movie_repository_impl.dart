import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/movie_remote_data_source.dart';

class MovieRepositoryImpl implements MovieRepository {
  final MovieRemoteDataSource remoteDataSource;

  MovieRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Movie>> getMovies() async {
    return await remoteDataSource.getMovies();
  }

  @override
  Future<Movie> createMovie(Movie movie) async {
    return await remoteDataSource.createMovie(movie);
  }

  @override
  Future<void> deleteMovie(int id) async {
    await remoteDataSource.deleteMovie(id);
  }

  @override
  Future<Movie> updateMovie(Movie movie) async {
    return await remoteDataSource.updateMovie(movie);
  }
}