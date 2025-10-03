import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/movie.dart';
import '../providers/movie_provider.dart';
import '../widgets/movie_card.dart';
import 'add_edit_movie_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MovieProvider>(context, listen: false).fetchMovies();
    });
  }

  // La función devuelve un 'Future<bool?>' para que el widget
  // sepa si el usuario confirmó (true) o canceló (false) la eliminación.
  Future<bool?> _showDeleteConfirmationDialog(BuildContext context, Movie movie) async {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: Text('¿Estás seguro de que quieres eliminar "${movie.title}"?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
            ),
            TextButton(
              child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(dialogContext).pop(true); 
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Lista de Películas'),
      ),
      body: Consumer<MovieProvider>(
        builder: (context, movieProvider, child) {
          if (movieProvider.isLoading && movieProvider.movies.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (movieProvider.errorMessage != null) {
            return Center(child: Text('Error: ${movieProvider.errorMessage}'));
          }
          if (movieProvider.movies.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.movie_creation_outlined, color: Colors.grey, size: 80),
                  SizedBox(height: 16),
                  Text('No hay películas en tu lista', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: movieProvider.movies.length,
            itemBuilder: (context, index) {
              final movie = movieProvider.movies[index];

              return Dismissible(
                key: Key(movie.id.toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.redAccent,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (direction) async {
                  final confirmed = await _showDeleteConfirmationDialog(context, movie);
                  if (confirmed == true) {
                    Provider.of<MovieProvider>(context, listen: false).removeMovie(movie.id);
                  }
                  return confirmed;
                },
                child: MovieCard(
                  movie: movie,
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddEditMoviePage(movie: movie),
                      ),
                    );
                  },
                  onDelete: () async {
                    final confirmed = await _showDeleteConfirmationDialog(context, movie);
                    if (confirmed == true) {
                      Provider.of<MovieProvider>(context, listen: false).removeMovie(movie.id);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEditMoviePage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}