import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../utils/constants.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _trendingController = ScrollController();
  final ScrollController _upcomingController = ScrollController();
  late PageController _pageController;
  int _currentIndex = 0;
  int _currentCarouselIndex = 0;
  Timer? _carouselTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.44);

    _carouselTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted && _pageController.hasClients) {
        final provider = Provider.of<MovieProvider>(context, listen: false);
        final int count = provider.movies.length > 5
            ? 5
            : provider.movies.length;
        if (count > 1) {
          int nextIndex = _currentCarouselIndex + 1;
          if (nextIndex >= count) {
            nextIndex = 0;
          }
          _pageController.animateToPage(
            nextIndex,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MovieProvider>(
        context,
        listen: false,
      ).searchMovies('Avengers', isNewSearch: true);
    });

    _trendingController.addListener(
      () => _onHorizontalScroll(_trendingController),
    );
    _upcomingController.addListener(
      () => _onHorizontalScroll(_upcomingController),
    );
  }

  void _onHorizontalScroll(ScrollController controller) {
    if (controller.position.pixels >=
        controller.position.maxScrollExtent - 50) {
      Provider.of<MovieProvider>(
        context,
        listen: false,
      ).searchMovies(_searchController.text);
    }
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _searchController.dispose();
    _trendingController.dispose();
    _upcomingController.dispose();
    _pageController.dispose();
    super.dispose();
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
            stops: [0.3, 1.0],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  ShaderMask(
                    shaderCallback: (rect) {
                      return LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black, Colors.transparent],
                        stops: const [0.5, 0.9],
                      ).createShader(
                        Rect.fromLTRB(0, 0, rect.width, rect.height),
                      );
                    },
                    blendMode: BlendMode.dstIn,
                    child: Image.asset(
                      'assets/images/img_home_page.png',
                      height: 520,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search Movie',
                          hintStyle: const TextStyle(color: Colors.white54),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Colors.white54,
                          ),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.1),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: const BorderSide(
                              color: Colors.white54,
                              width: 1,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: const BorderSide(
                              color: Colors.white54,
                              width: 0.5,
                            ),
                          ),
                        ),
                        onSubmitted: (value) {
                          Provider.of<MovieProvider>(
                            context,
                            listen: false,
                          ).searchMovies(value, isNewSearch: true);
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 200,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildPill('Drama'),
                            const SizedBox(width: 8),
                            _buildPill('12+'),
                            const SizedBox(width: 8),
                            _buildPill('Drama'),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Consumer<MovieProvider>(
                          builder: (context, provider, child) {
                            if (provider.isLoading && provider.movies.isEmpty) {
                              return const SizedBox(
                                height: 250,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.primaryRed,
                                  ),
                                ),
                              );
                            }
                            final carouselCount = provider.movies.length > 5
                                ? 5
                                : provider.movies.length;
                            if (carouselCount == 0)
                              return const SizedBox(height: 250);

                            return SizedBox(
                              height: 250,
                              child: PageView.builder(
                                controller: _pageController,
                                itemCount: carouselCount,
                                onPageChanged: (index) {
                                  setState(() {
                                    _currentCarouselIndex = index;
                                  });
                                },
                                itemBuilder: (context, index) {
                                  final movie = provider.movies[index];
                                  return AnimatedBuilder(
                                    animation: _pageController,
                                    builder: (context, child) {
                                      double value = 1.0;
                                      if (_pageController
                                          .position
                                          .haveDimensions) {
                                        value = _pageController.page! - index;
                                        value = (1 - (value.abs() * 0.15))
                                            .clamp(0.85, 1.0);
                                      } else {
                                        value = index == 0 ? 1.0 : 0.85;
                                      }
                                      return Center(
                                        child: SizedBox(
                                          height:
                                              Curves.easeOut.transform(value) *
                                              250,
                                          width:
                                              Curves.easeOut.transform(value) *
                                              160,
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: GestureDetector(
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => DetailsScreen(
                                            imdbId: movie.imdbId,
                                          ),
                                        ),
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.5,
                                              ),
                                              blurRadius: 10,
                                              offset: const Offset(0, 5),
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              movie.poster.isEmpty ||
                                                      movie.poster == 'N/A'
                                                  ? Container(
                                                      color: AppColors
                                                          .ticketBackground,
                                                      child: const Icon(
                                                        Icons.movie,
                                                        size: 50,
                                                        color: Colors.white54,
                                                      ),
                                                    )
                                                  : Image.network(
                                                      movie.poster,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (c, e, s) =>
                                                          Container(
                                                            color: AppColors
                                                                .ticketBackground,
                                                            child: const Icon(
                                                              Icons.error,
                                                              size: 50,
                                                              color: Colors
                                                                  .white54,
                                                            ),
                                                          ),
                                                    ),
                                              Align(
                                                alignment:
                                                    Alignment.bottomCenter,
                                                child: Container(
                                                  width: double.infinity,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 16,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      begin:
                                                          Alignment.topCenter,
                                                      end: Alignment
                                                          .bottomCenter,
                                                      colors: [
                                                        Colors.transparent,
                                                        Colors.black
                                                            .withOpacity(0.9),
                                                      ],
                                                    ),
                                                  ),
                                                  child: const Text(
                                                    'Book Now',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // The top Stack occupies its image height loosely, but Positioned elements don't alter height flow.
            // Image is 520h. Safely, the content starts 200h + pills + 250 carousel = 500h. So they overlap near the bottom!
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 20),
                child: Consumer<MovieProvider>(
                  builder: (context, provider, child) {
                    final carouselCount = provider.movies.length > 5
                        ? 5
                        : provider.movies.length;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        carouselCount,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: _currentCarouselIndex == index ? 16 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _currentCarouselIndex == index
                                ? Colors.white
                                : Colors.white54,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Trending Movie Near You',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12), // Reduced height spacing
                  Consumer<MovieProvider>(
                    builder: (context, provider, child) {
                      return SizedBox(
                        height: 120, // Reduced height for landscape-ish cards
                        child: ListView.builder(
                          controller: _trendingController,
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: provider.movies.length,
                          itemBuilder: (context, index) {
                            final reversedIndex =
                                provider.movies.length - 1 - index;
                            if (reversedIndex < 0)
                              return const SizedBox.shrink();
                            final movie = provider.movies[reversedIndex];
                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      DetailsScreen(imdbId: movie.imdbId),
                                ),
                              ),
                              child: Container(
                                width: 220,
                                margin: const EdgeInsets.only(right: 16),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child:
                                      movie.poster.isEmpty ||
                                          movie.poster == 'N/A'
                                      ? Container(
                                          color: AppColors.ticketBackground,
                                          child: const Icon(
                                            Icons.movie,
                                            color: Colors.white54,
                                          ),
                                        )
                                      : Image.network(
                                          movie.poster,
                                          fit: BoxFit.cover,
                                          alignment: Alignment.topCenter,
                                          errorBuilder: (c, e, s) => Container(
                                            color: AppColors.ticketBackground,
                                            child: const Icon(
                                              Icons.error,
                                              color: Colors.white54,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Upcoming',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Consumer<MovieProvider>(
                    builder: (context, provider, child) {
                      return SizedBox(
                        height: 180,
                        child: ListView.builder(
                          controller: _upcomingController,
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount:
                              provider.movies.length +
                              (provider.hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == provider.movies.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: CircularProgressIndicator(
                                    color: AppColors.primaryRed,
                                  ),
                                ),
                              );
                            }
                            final movie = provider.movies[index];
                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      DetailsScreen(imdbId: movie.imdbId),
                                ),
                              ),
                              child: Container(
                                width: 120,
                                margin: const EdgeInsets.only(right: 16),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      movie.poster.isEmpty ||
                                              movie.poster == 'N/A'
                                          ? Container(
                                              color: AppColors.ticketBackground,
                                              child: const Icon(
                                                Icons.movie,
                                                color: Colors.white54,
                                              ),
                                            )
                                          : Image.network(
                                              movie.poster,
                                              fit: BoxFit.cover,
                                              errorBuilder: (c, e, s) =>
                                                  Container(
                                                    color: AppColors
                                                        .ticketBackground,
                                                    child: const Icon(
                                                      Icons.error,
                                                      color: Colors.white54,
                                                    ),
                                                  ),
                                            ),
                                      Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Colors.transparent,
                                                Colors.black.withOpacity(0.9),
                                              ],
                                            ),
                                          ),
                                          child: const Text(
                                            'Book Now',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryRed,
        unselectedItemColor: Colors.white54,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Find'),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_border),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
