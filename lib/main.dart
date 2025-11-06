
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MoviesApp());
}

class MoviesApp extends StatelessWidget {
  const MoviesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.poppinsTextTheme();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Top Movies',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        textTheme: textTheme.copyWith(
          headlineLarge: textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          headlineMedium: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          headlineSmall: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          titleLarge: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          titleMedium: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          titleSmall: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
          bodyLarge: textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
          bodyMedium: textTheme.bodyMedium?.copyWith(color: AppColors.textTertiary),
          bodySmall: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          primary: AppColors.accent,
          background: AppColors.background,
          secondary: AppColors.primaryDark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class _RoundedIconButton extends StatelessWidget {
  const _RoundedIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.75),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.14),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.primaryDark, size: 26),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              'Search',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Icon(
              CupertinoIcons.search,
              color: AppColors.accent,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _DaySchedule {
  const _DaySchedule({required this.label, required this.day, required this.isSelected});

  final String label;
  final String day;
  final bool isSelected;
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.schedule});

  final _DaySchedule schedule;

  @override
  Widget build(BuildContext context) {
    final isSelected = schedule.isSelected;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      width: 78,
      decoration: BoxDecoration(
        gradient: isSelected
            ? const LinearGradient(
                colors: [AppColors.accent, Color(0xFFF864A1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isSelected ? null : Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isSelected ? 0.15 : 0.05),
            blurRadius: isSelected ? 26 : 14,
            offset: const Offset(0, 12),
          ),
        ],
        border: isSelected
            ? null
            : Border.all(
                color: const Color(0xFFE8E8F2),
                width: 1.4,
              ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              schedule.label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isSelected ? Colors.white : AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              schedule.day,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrailerCard extends StatelessWidget {
  const _TrailerCard({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final imageUrl = MoviesRepository.buildImageUrl(
      movie.backdropPath.isNotEmpty ? movie.backdropPath : movie.posterPath,
      size: 'w342',
    );

    return SizedBox(
      width: 168,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: Colors.white),
                        errorWidget: (_, __, ___) => Container(color: Colors.white),
                      )
                    : Container(color: Colors.white),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.04),
                      Colors.black.withOpacity(0.55),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.82),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child:
                      const Icon(Icons.play_arrow_rounded, color: AppColors.primaryDark, size: 24),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 16,
                child: Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CastChip extends StatelessWidget {
  const _CastChip({required this.member});

  final CastMember member;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: member.hasProfile
                ? CachedNetworkImage(
                    imageUrl: MoviesRepository.buildImageUrl(member.profilePath, size: 'w185'),
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: Colors.white),
                    errorWidget: (_, __, ___) => _CastPlaceholder(name: member.name),
                  )
                : _CastPlaceholder(name: member.name),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 74,
          child: Text(
            member.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _CastPlaceholder extends StatelessWidget {
  const _CastPlaceholder({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isNotEmpty ? trimmed.substring(0, 1).toUpperCase() : '?';
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.accent, AppColors.accentLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Oops!',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.primaryDark),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

class MovieDetailsScreen extends StatefulWidget {
  const MovieDetailsScreen({super.key, required this.movie});

  final Movie movie;

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  late Future<Movie> _detailsFuture;

  @override
  void initState() {
    super.initState();
    _detailsFuture = _loadDetails();
  }

  Future<Movie> _loadDetails() async {
    try {
      final details = await MoviesRepository.instance.fetchMovieDetails(widget.movie.id);
      final poster = details.posterPath.isEmpty ? widget.movie.posterPath : details.posterPath;
      final backdrop =
          details.backdropPath.isEmpty ? widget.movie.backdropPath : details.backdropPath;
      return details.copyWith(
        posterPath: poster,
        backdropPath: backdrop,
      );
    } catch (_) {
      return widget.movie;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<Movie>(
          future: _detailsFuture,
          builder: (context, snapshot) {
            final isLoading = snapshot.connectionState == ConnectionState.waiting;
            final movie = snapshot.data ?? widget.movie;

            return Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _PosterHero(movie: movie, isLoading: isLoading),
                            Positioned(
                              left: 32,
                              right: 32,
                              bottom: -70,
                              child: _SummaryCard(movie: movie, isLoading: isLoading),
                            ),
                          ],
                        ),
                        const SizedBox(height: 90),
                        _DetailsSection(movie: movie, isLoading: isLoading),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 16,
                  left: 16,
                  child: _RoundedIconButton(
                    icon: Icons.chevron_left_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class MovieCard extends StatelessWidget {
  const MovieCard({super.key, required this.movie, required this.onTap});

  final Movie movie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final posterUrl = MoviesRepository.buildImageUrl(movie.posterPath, size: 'w500');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 210,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withOpacity(0.16),
              blurRadius: 40,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (posterUrl.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: posterUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: Colors.white),
                  errorWidget: (_, __, ___) => Container(color: Colors.white),
                )
              else
                Container(color: Colors.white),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.75),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        RatingStars(rating: movie.ratingOutOfFive, iconSize: 18),
                        const SizedBox(width: 12),
                        Text(
                          movie.releaseYear,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white70,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PosterHero extends StatelessWidget {
  const _PosterHero({required this.movie, required this.isLoading});

  final Movie movie;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final heroUrl = MoviesRepository.buildImageUrl(
      movie.posterPath.isNotEmpty ? movie.posterPath : movie.backdropPath,
      size: 'w780',
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (heroUrl.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: heroUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: Colors.black12),
                  errorWidget: (_, __, ___) => Container(color: Colors.black12),
                )
              else
                Container(color: Colors.black12),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.05),
                      Colors.black.withOpacity(0.45),
                    ],
                  ),
                ),
              ),
              if (isLoading)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.25),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.movie, required this.isLoading});

  final Movie movie;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedOpacity(
      opacity: isLoading ? 0.7 : 1,
      duration: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 26,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    movie.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.imdbYellow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'IMDb',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.black87,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            RatingStars(rating: movie.ratingOutOfFive),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DetailFact(title: 'Year', value: movie.releaseYear),
                DetailFact(title: 'Type', value: 'Movie'),
                DetailFact(title: 'Hour', value: movie.runtimeLabel),
                DetailFact(
                  title: 'Director',
                  value: movie.director.isNotEmpty ? movie.director : 'Unknown',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsSection extends StatelessWidget {
  const _DetailsSection({required this.movie, required this.isLoading});

  final Movie movie;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Plot Summary',
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            movie.overview.isNotEmpty
                ? movie.overview
                : 'No synopsis available for this movie at the moment.',
            style: theme.textTheme.bodyLarge?.copyWith(
              height: 1.6,
              color: AppColors.textSecondary.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 26),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: movie.genres.isNotEmpty
                ? movie.genres.map((genre) => GenrePill(label: genre)).toList(growable: false)
                : <Widget>[GenrePill(label: 'Uncategorized')],
          ),
          const SizedBox(height: 28),
          if (movie.cast.isNotEmpty) ...[
            Text(
              'Cast',
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  final member = movie.cast[index];
                  return _CastChip(member: member);
                },
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemCount: movie.cast.length,
              ),
            ),
          ],
          if (isLoading)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class DetailFact extends StatelessWidget {
  const DetailFact({super.key, required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class GenrePill extends StatelessWidget {
  const GenrePill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.iconSize = 22});

  final double rating;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final full = rating.floor();
    final hasHalf = rating - full >= 0.5;

    return Row(
      children: List.generate(5, (index) {
        if (index < full) {
          return Icon(Icons.star_rounded, color: Colors.amber, size: iconSize);
        }
        if (index == full && hasHalf) {
          return Icon(Icons.star_half_rounded, color: Colors.amber, size: iconSize);
        }
        return Icon(Icons.star_outline_rounded, color: Colors.amber, size: iconSize);
      }),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Movie>> _trendingFuture;
  final List<_DaySchedule> _days = const <_DaySchedule>[
    _DaySchedule(label: 'Th', day: '15', isSelected: false),
    _DaySchedule(label: 'Fri', day: '16', isSelected: true),
    _DaySchedule(label: 'Sat', day: '17', isSelected: false),
    _DaySchedule(label: 'Sun', day: '18', isSelected: false),
    _DaySchedule(label: 'Mon', day: '19', isSelected: false),
  ];

  @override
  void initState() {
    super.initState();
    _trendingFuture = MoviesRepository.instance.fetchTrendingMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder<List<Movie>>(
          future: _trendingFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final message = snapshot.error is StateError
                  ? (snapshot.error! as StateError).message
                  : 'Failed to load trending movies. Please try again.';
              return _ErrorState(message: message, onRetry: _onRetry);
            }
            final movies = snapshot.data ?? const <Movie>[];
            if (movies.isEmpty) {
              return _ErrorState(
                message: 'No trending movies available right now.',
                onRetry: _onRetry,
              );
            }
            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        const _SearchField(),
                        const SizedBox(height: 32),
                        _buildHeadline(context),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 112,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemBuilder: (context, index) {
                              final schedule = _days[index];
                              return _DayChip(schedule: schedule);
                            },
                            separatorBuilder: (_, __) => const SizedBox(width: 18),
                            itemCount: _days.length,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 300,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        final movie = movies[index];
                        return MovieCard(
                          movie: movie,
                          onTap: () => _openDetails(movie),
                        );
                      },
                      separatorBuilder: (_, __) => const SizedBox(width: 20),
                      itemCount: movies.length,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 32),
                        Text(
                          'Trailers',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 120,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemBuilder: (context, index) {
                              final movie = movies[index % movies.length];
                              return _TrailerCard(movie: movie);
                            },
                            separatorBuilder: (_, __) => const SizedBox(width: 16),
                            itemCount: min(movies.length, 6),
                          ),
                        ),
                        const SizedBox(height: 32),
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

  Widget _buildHeadline(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Explore',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Top Movies',
          style: theme.textTheme.headlineLarge?.copyWith(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }

  void _onRetry() {
    setState(() {
      _trendingFuture = MoviesRepository.instance.fetchTrendingMovies();
    });
  }

  void _openDetails(Movie movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MovieDetailsScreen(movie: movie),
      ),
    );
  }
}

class AppColors {
  AppColors._();

  static const Color background = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFFF54784);
  static const Color accentLight = Color(0xFFFFB3CD);
  static const Color primaryDark = Color(0xFF1B1C34);
  static const Color textPrimary = Color(0xFF1B1C34);
  static const Color textSecondary = Color(0xFF282B52);
  static const Color textTertiary = Color(0xFF6A6C8E);
  static const Color textMuted = Color(0xFF9DA0BE);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color chipBackground = Color(0xFFEEF0FF);
  static const Color imdbYellow = Color(0xFFFFC640);
  static const LinearGradient screenGradient = LinearGradient(
    colors: [Color(0xFFFDE2EB), Color(0xFFFFF6FA)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.voteAverage,
    required this.releaseDate,
    this.runtime = 0,
    this.genres = const <String>[],
    this.director = '',
    this.cast = const <CastMember>[],
  });

  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final double voteAverage;
  final String releaseDate;
  final int runtime;
  final List<String> genres;
  final String director;
  final List<CastMember> cast;

  bool get hasPoster => posterPath.isNotEmpty;

  double get ratingOutOfFive => (voteAverage / 2).clamp(0.0, 5.0);

  String get ratingLabel => '${ratingOutOfFive.toStringAsFixed(1)}/5';

  String get releaseYear {
    if (releaseDate.isEmpty) {
      return 'N/A';
    }
    final parsed = DateTime.tryParse(releaseDate);
    return parsed != null ? parsed.year.toString() : 'N/A';
  }

  String get runtimeLabel {
    if (runtime <= 0) {
      return 'N/A';
    }
    final hours = runtime ~/ 60;
    final minutes = runtime % 60;
    if (hours == 0) {
      return '${minutes}m';
    }
    return '${hours}h ${minutes}m';
  }

  Movie copyWith({
    String? overview,
    String? posterPath,
    String? backdropPath,
    double? voteAverage,
    String? releaseDate,
    int? runtime,
    List<String>? genres,
    String? director,
    List<CastMember>? cast,
  }) {
    return Movie(
      id: id,
      title: title,
      overview: overview ?? this.overview,
      posterPath: posterPath ?? this.posterPath,
      backdropPath: backdropPath ?? this.backdropPath,
      voteAverage: voteAverage ?? this.voteAverage,
      releaseDate: releaseDate ?? this.releaseDate,
      runtime: runtime ?? this.runtime,
      genres: genres ?? this.genres,
      director: director ?? this.director,
      cast: cast ?? this.cast,
    );
  }

  factory Movie.fromTrendingJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as int,
      title: _readTitle(json),
      overview: (json['overview'] ?? '') as String,
      posterPath: (json['poster_path'] ?? '') as String,
      backdropPath: (json['backdrop_path'] ?? '') as String,
      voteAverage: _asDouble(json['vote_average']),
      releaseDate: (json['release_date'] ?? json['first_air_date'] ?? '') as String,
    );
  }

  factory Movie.fromDetailsJson(Map<String, dynamic> json) {
    final genresJson = json['genres'] as List<dynamic>? ?? const [];
    final genreNames = genresJson
        .map((entry) => (entry as Map<String, dynamic>)['name'] as String? ?? '')
        .where((name) => name.isNotEmpty)
        .toList(growable: false);

    return Movie(
      id: json['id'] as int,
      title: _readTitle(json),
      overview: (json['overview'] ?? '') as String,
      posterPath: (json['poster_path'] ?? '') as String,
      backdropPath: (json['backdrop_path'] ?? '') as String,
      voteAverage: _asDouble(json['vote_average']),
      releaseDate: (json['release_date'] ?? json['first_air_date'] ?? '') as String,
      runtime: (json['runtime'] ?? 0) as int,
      genres: genreNames,
    );
  }

  static String _readTitle(Map<String, dynamic> json) {
    return (json['title'] ??
            json['name'] ??
            json['original_title'] ??
            json['original_name'] ??
            'Unknown Title')
        as String;
  }

  static double _asDouble(dynamic value) {
    if (value == null) {
      return 0;
    }
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString()) ?? 0;
  }
}

class CastMember {
  const CastMember({required this.name, required this.profilePath});

  final String name;
  final String profilePath;

  bool get hasProfile => profilePath.isNotEmpty;
}
class MoviesRepository {
  MoviesRepository._()
      : _client = Dio(
          BaseOptions(
            baseUrl: _baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
          ),
        );

  static final MoviesRepository instance = MoviesRepository._();

  final Dio _client;

  static const String _baseUrl = 'https://api.themoviedb.org/3';
  static const String _imageBaseUrl = 'https://image.tmdb.org/t/p/';
  static const String _apiKey =
      String.fromEnvironment('TMDB_API_KEY', defaultValue: 'bfc7051a2de633808ea085882295e1ae');

  static String buildImageUrl(String path, {String size = 'w500'}) {
    if (path.isEmpty) {
      return '';
    }
    return '$_imageBaseUrl$size$path';
  }

  Map<String, dynamic> get _defaultQuery => <String, dynamic>{
        'api_key': _apiKey,
        'language': 'en-US',
      };

  void _ensureApiKey() {
    if (_apiKey.isEmpty || _apiKey == 'YOUR_TMDB_API_KEY') {
      throw StateError(
        'TMDB API key is missing. Supply it with --dart-define=TMDB_API_KEY=YOUR_KEY.',
      );
    }
  }

  Future<List<Movie>> fetchTrendingMovies() async {
    _ensureApiKey();
    final response = await _client.get<Map<String, dynamic>>(
      '/trending/movie/week',
      queryParameters: _defaultQuery,
    );
    final results = response.data?['results'] as List<dynamic>? ?? const [];
    return results
        .map((item) => Movie.fromTrendingJson(item as Map<String, dynamic>))
        .where((movie) => movie.hasPoster)
        .take(12)
        .toList(growable: false);
  }

  Future<Movie> fetchMovieDetails(int movieId) async {
    _ensureApiKey();
    final response = await _client.get<Map<String, dynamic>>(
      '/movie/$movieId',
      queryParameters: <String, dynamic>{
        ..._defaultQuery,
        'append_to_response': 'credits',
      },
    );
    final data = response.data ?? <String, dynamic>{};
    final base = Movie.fromDetailsJson(data);
    final credits = data['credits'] as Map<String, dynamic>? ?? const {};
    final castJson = credits['cast'] as List<dynamic>? ?? const [];
    final crewJson = credits['crew'] as List<dynamic>? ?? const [];

    String director = '';
    for (final entry in crewJson) {
      final crewMember = entry as Map<String, dynamic>;
      final job = crewMember['job'] as String? ?? '';
      if (job == 'Director') {
        director = crewMember['name'] as String? ?? '';
        if (director.isNotEmpty) {
          break;
        }
      }
    }

    final cast = castJson.map((entry) {
      final castMap = entry as Map<String, dynamic>;
      final name = (castMap['name'] ?? '') as String;
      final profile = (castMap['profile_path'] ?? '') as String;
      if (name.isEmpty) {
        return null;
      }
      return CastMember(name: name, profilePath: profile);
    }).whereType<CastMember>().take(8).toList(growable: false);

    return base.copyWith(
      director: director,
      cast: cast,
    );
  }
}
