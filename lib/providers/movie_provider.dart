import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';

class MovieProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Movie> _movies = [];
  List<Movie> get movies => _movies;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  int _currentPage = 1;
  String _currentQuery = 'Avengers';

  MovieDetails? _selectedMovieDetails;
  MovieDetails? get selectedMovieDetails => _selectedMovieDetails;

  Future<void> searchMovies(String query, {bool isNewSearch = false}) async {
    if (isNewSearch) {
      _movies = [];
      _currentPage = 1;
      _hasMore = true;
      _currentQuery = query.isEmpty ? 'Avengers' : query;
    }

    if (!_hasMore || _isLoading) return;

    _isLoading = true;
    Future.microtask(() => notifyListeners());

    try {
      final fetchedMovies = await _apiService.searchMovies(_currentQuery, _currentPage);
      if (fetchedMovies.isEmpty) {
        _hasMore = false;
      } else {
        _movies.addAll(fetchedMovies);
        _currentPage++;
      }
    } catch (e) {
      _hasMore = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getMovieDetails(String imdbId) async {
    _isLoading = true;
    _selectedMovieDetails = null;
    notifyListeners();

    try {
      _selectedMovieDetails = await _apiService.getMovieDetails(imdbId);
    } catch (e) {
      _selectedMovieDetails = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
