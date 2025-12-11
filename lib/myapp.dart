import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/movies/data/datasources/movie_remote_data_source.dart';
import 'features/movies/data/repositories/movie_repository_impl.dart';
import 'features/movies/domain/usecases/create_movie.dart';
import 'features/movies/domain/usecases/delete_movie.dart';
import 'features/movies/domain/usecases/get_movies.dart';
import 'features/movies/domain/usecases/update_movie.dart';
import 'features/movies/presentation/pages/home_page.dart';
import 'features/movies/presentation/providers/movie_provider.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MovieProvider>(
          create: (_) {
            final dataSource = MovieRemoteDataSource();

            final repository = MovieRepositoryImpl(remoteDataSource: dataSource);
            return MovieProvider(
              getMoviesUseCase: GetMovies(repository),
              createMovieUseCase: CreateMovie(repository),
              updateMovieUseCase: UpdateMovie(repository),
              deleteMovieUseCase: DeleteMovie(repository),
            );
          },
        ),
      ],
      child: MaterialApp(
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
      ),
    );
  }
}