import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:movie_wishlist_app/features/movies/data/datasources/movie_remote_data_source.dart';
import 'package:movie_wishlist_app/features/movies/data/repositories/movie_repository_impl.dart';
import 'package:movie_wishlist_app/features/movies/domain/repositories/movie_repository.dart';
import 'package:movie_wishlist_app/features/movies/domain/usecases/get_movies.dart';
import 'package:movie_wishlist_app/features/movies/presentation/pages/home_page.dart';
import 'package:movie_wishlist_app/features/movies/presentation/providers/movie_provider.dart';
import 'package:movie_wishlist_app/features/movies/domain/usecases/create_movie.dart';
import 'package:movie_wishlist_app/features/movies/domain/usecases/update_movie.dart';
import 'package:movie_wishlist_app/features/movies/domain/usecases/delete_movie.dart';

void main() {

  final MovieRemoteDataSource remoteDataSource = MovieRemoteDataSource();
  final MovieRepository repository = MovieRepositoryImpl(remoteDataSource: remoteDataSource);
  final GetMovies getMoviesUseCase = GetMovies(repository);
  final CreateMovie createMovieUseCase = CreateMovie(repository);
  final UpdateMovie updateMovieUseCase = UpdateMovie(repository);
  final DeleteMovie deleteMovieUseCase = DeleteMovie(repository);

  runApp(
    ChangeNotifierProvider(
      create: (context) => MovieProvider(
        getMoviesUseCase: getMoviesUseCase,
        createMovieUseCase: createMovieUseCase,
        updateMovieUseCase: updateMovieUseCase,
        deleteMovieUseCase: deleteMovieUseCase,
      ),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
const MyApp({super.key});

@override
Widget build(BuildContext context) {
return MaterialApp(
title: 'Movie Wishlist',
debugShowCheckedModeBanner: false,

theme: ThemeData(

brightness: Brightness.dark,


scaffoldBackgroundColor: Colors.black,


appBarTheme: const AppBarTheme(
backgroundColor: Colors.black,
elevation: 0, 
),


colorScheme: const ColorScheme.dark(
primary: Colors.orange,  
secondary: Colors.orange, 
),


elevatedButtonTheme: ElevatedButtonThemeData(
style: ElevatedButton.styleFrom(
backgroundColor: Colors.orange,
foregroundColor: Colors.black, 
padding: const EdgeInsets.symmetric(vertical: 16),
textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
),
),
),
home: const HomePage(),
);
}
}