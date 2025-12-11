import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../../../../core/error/exception.dart';
import '../../../../core/network/http_client.dart';
import '../../domain/entities/movie.dart';
import '../models/movie_model.dart';

class MovieRemoteDataSource {
  // Usamos el cliente Singleton
  final http.Client client = HttpClient().client;

  // Obtenemos la URL del archivo .env
  final String apiUrl = dotenv.env['API_URL'] ?? '';

  Future<List<MovieModel>> getMovies() async {
    final uri = Uri.parse('$apiUrl/movies');

    try {
      final response = await client.get(uri);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => MovieModel.fromJson(json)).toList();
      } else {
        throw ServerException('Error al cargar películas: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw NetworkException(e.toString());
    }
  }

  Future<MovieModel> createMovie(Movie movie) async {
    final uri = Uri.parse('$apiUrl/movies');

    final movieModel = MovieModel(
      id: 0,
      title: movie.title,
      description: movie.description,
      releaseDate: movie.releaseDate,
    );

    try {
      final response = await client.post(
        uri,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(movieModel.toJson()),
      );

      if (response.statusCode == 201) {
        return MovieModel.fromJson(jsonDecode(response.body));
      } else {
        throw ServerException('Error al crear película: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw NetworkException(e.toString());
    }
  }

  Future<MovieModel> updateMovie(Movie movie) async {
    final uri = Uri.parse('$apiUrl/movies/${movie.id}');

    final movieModel = MovieModel(
      id: movie.id,
      title: movie.title,
      description: movie.description,
      releaseDate: movie.releaseDate,
    );

    try {
      final response = await client.put(
        uri,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(movieModel.toJson()),
      );

      if (response.statusCode == 200) {
        return MovieModel.fromJson(jsonDecode(response.body));
      } else {
        throw ServerException('Error al actualizar película: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw NetworkException(e.toString());
    }
  }

  Future<void> deleteMovie(int id) async {
    final uri = Uri.parse('$apiUrl/movies/$id');

    try {
      final response = await client.delete(uri);

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException('Error al eliminar película: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw NetworkException(e.toString());
    }
  }
}