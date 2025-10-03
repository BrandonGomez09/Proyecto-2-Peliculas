import 'package:flutter/material.dart';
import '../../domain/entities/movie.dart';
import '../../domain/usecases/get_movies.dart';
import '../../domain/usecases/create_movie.dart';
import '../../domain/usecases/update_movie.dart';
import '../../domain/usecases/delete_movie.dart';

class MovieProvider extends ChangeNotifier {
  final GetMovies getMoviesUseCase;
  final CreateMovie createMovieUseCase;
  final UpdateMovie updateMovieUseCase;
  final DeleteMovie deleteMovieUseCase;

  MovieProvider({
    required this.getMoviesUseCase,
    required this.createMovieUseCase,
    required this.updateMovieUseCase,
    required this.deleteMovieUseCase,
  });

  bool _isLoading = false;
  List<Movie> _movies = [];
  String? _errorMessage;

  bool get isLoading => _isLoading;
  List<Movie> get movies => _movies;
  String? get errorMessage => _errorMessage;

  Future<void> fetchMovies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); 

    try {
      _movies = await getMoviesUseCase.call();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners(); 
    }
  }

  Future<void> addMovie(Movie movie) async {
    try {

      final newMovie = await createMovieUseCase.call(movie);
      _movies.add(newMovie);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> editMovie(Movie movie) async {
    try {
      final updatedMovie = await updateMovieUseCase.call(movie);
      final index = _movies.indexWhere((m) => m.id == updatedMovie.id);
      if (index != -1) {
        _movies[index] = updatedMovie;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> removeMovie(int id) async {
    try {
      await deleteMovieUseCase.call(id);
      _movies.removeWhere((movie) => movie.id == id);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}