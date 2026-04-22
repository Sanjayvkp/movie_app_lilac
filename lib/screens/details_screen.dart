import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../utils/constants.dart';
import '../widgets/date_selector.dart';

class DetailsScreen extends StatefulWidget {
  final String imdbId;
  const DetailsScreen({super.key, required this.imdbId});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MovieProvider>(context, listen: false).getMovieDetails(widget.imdbId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3B0918), Color(0xFF0E0E10)],
            stops: [0.2, 0.8],
          ),
        ),
        child: Consumer<MovieProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator(color: AppColors.primaryRed));
            }
            if (provider.selectedMovieDetails == null) {
              return const Center(child: Text('Failed to load details', style: TextStyle(color: Colors.white)));
            }

            final movie = provider.selectedMovieDetails!;
            final List<String> genres = movie.genre.split(',').map((e) => e.trim()).toList();
            final List<String> actors = movie.actors.split(',').map((e) => e.trim()).toList();

            return Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          movie.poster != 'N/A' && movie.poster.isNotEmpty
                              ? Image.network(
                                  movie.poster,
                                  height: 300,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.topCenter,
                                  errorBuilder: (c, e, s) => Container(height: 300, color: Colors.black26),
                                )
                              : Container(height: 300, color: Colors.black26),
                          Positioned(
                            top: 40,
                            left: 16,
                            child: Container(
                              decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                              child: IconButton(
                                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 40,
                            right: 16,
                            child: Row(
                              children: [
                                Container(
                                  decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                                  child: IconButton(icon: const Icon(Icons.favorite_border, color: Colors.white, size: 20), onPressed: () {}),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                                  child: IconButton(icon: const Icon(Icons.share, color: Colors.white, size: 20), onPressed: () {}),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            bottom: 16,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.play_arrow, color: Colors.white, size: 16),
                                    SizedBox(width: 8),
                                    Text('Watch Trailer', style: TextStyle(color: Colors.white, fontSize: 12)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: genres.map((g) => _buildGenrePill(g)).toList(),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              movie.title,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                _buildInfoPill(movie.rated.isNotEmpty && movie.rated != 'N/A' ? movie.rated : 'PG-13'),
                                _buildInfoPill(movie.language.isNotEmpty && movie.language != 'N/A' ? movie.language.split(',')[0] : 'English'),
                                _buildInfoPill(movie.runtime.isNotEmpty && movie.runtime != 'N/A' ? movie.runtime : '2 hr 10 min'),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Text(
                              movie.plot,
                              style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.6),
                            ),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: const BoxDecoration(
                                border: Border(
                                  top: BorderSide(color: Colors.white10),
                                  bottom: BorderSide(color: Colors.white10),
                                ),
                              ),
                              child: IntrinsicHeight(
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.only(right: 16),
                                      decoration: const BoxDecoration(
                                        border: Border(right: BorderSide(color: Colors.white24, width: 1)),
                                      ),
                                      child: const RotatedBox(
                                        quarterTurns: 3,
                                        child: Text('Cast', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: SizedBox(
                                        height: 50,
                                        child: ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: actors.length,
                                          itemBuilder: (context, index) {
                                            return Padding(
                                              padding: const EdgeInsets.only(right: 24),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(actors[index], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                                  const SizedBox(height: 4),
                                                  const Text('Actor', style: TextStyle(color: Colors.white54, fontSize: 12)),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 250), 
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    decoration: const BoxDecoration(
                      color: Color(0xFF09090B),
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                        ),
                        const SizedBox(height: 24),
                        DateSelector(movieTitle: movie.title, moviePoster: movie.poster),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGenrePill(String text) {
    String emoji = '🎬';
    if (text.toLowerCase().contains('action')) emoji = '💥';
    if (text.toLowerCase().contains('sci-fi') || text.toLowerCase().contains('science')) emoji = '🌌';
    if (text.toLowerCase().contains('comedy')) emoji = '😂';
    if (text.toLowerCase().contains('drama')) emoji = '🎭';
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildInfoPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    );
  }
}
