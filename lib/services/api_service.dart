import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import '../utils/constants.dart';

class ApiService {
  static const String baseUrl = 'https://omdbapi.com/';

  Future<List<Movie>> searchMovies(String query, int page) async {
    final response = await http.get(Uri.parse('$baseUrl?apikey=$omdbApiKey&s=$query&page=$page'));
    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['Response'] == 'True') {
        final List<dynamic> searchResults = jsonResponse['Search'];
        return searchResults.map((m) => Movie.fromJson(m)).toList();
      }
    }
    return [];
  }

  Future<MovieDetails?> getMovieDetails(String imdbId) async {
    final response = await http.get(Uri.parse('$baseUrl?apikey=$omdbApiKey&i=$imdbId&plot=full'));
    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['Response'] == 'True') {
        return MovieDetails.fromJson(jsonResponse);
      }
    }
    return null;
  }
}
