import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/movie.dart';
import '../models/movie_model.dart';

class MovieRemoteDataSource {
  final String _baseUrl = 'http://10.78.142.75:3000/api';

  Future<List<MovieModel>> getMovies() async {
    final response = await http.get(Uri.parse('$_baseUrl/movies'));

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((json) => MovieModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load movies');
    }
  }

  Future<MovieModel> createMovie(Movie movie) async {
    final movieModel = MovieModel(
        id: 0,
        title: movie.title,
        description: movie.description,
        releaseDate: movie.releaseDate);

    final response = await http.post(
      Uri.parse('$_baseUrl/movies'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(movieModel.toJson()),
    );

    if (response.statusCode == 201) {
      return MovieModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create movie');
    }
  }

  Future<MovieModel> updateMovie(Movie movie) async {
    final movieModel = MovieModel(
        id: movie.id,
        title: movie.title,
        description: movie.description,
        releaseDate: movie.releaseDate);

    final response = await http.put(
      Uri.parse('$_baseUrl/movies/${movie.id}'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(movieModel.toJson()),
    );

    if (response.statusCode == 200) {
      return MovieModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update movie');
    }
  }

  Future<void> deleteMovie(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/movies/$id'),
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete movie');
    }
  }
}