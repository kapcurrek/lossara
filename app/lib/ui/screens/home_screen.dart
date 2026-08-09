import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/navidrome/cover_art_uri_builder.dart';
import '../../domain/navidrome/api_failure.dart';
import '../../features/home/home_album.dart';
import '../../features/home/home_controller.dart';
import '../../shell/breakpoint.dart';
import '../../theme/theme.dart';
import 'empty_state_screen.dart';

/// Home route — the recently added albums from the connected Navidrome server.
///
/// Reads [recentAlbumsProvider] and renders one of four honest states: a
/// loading skeleton, an empty library, a recoverable error with retry, or the
/// responsive album grid. Data is fetched through the repository/provider; this
/// widget contains no data-fetching or Subsonic logic itself.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(recentAlbumsProvider);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: albums.when(
          loading: () => const _HomeSkeleton(),
          error: (error, _) => _HomeError(
            message: _errorMessage(error),
            onRetry: () => ref.invalidate(recentAlbumsProvider),
          ),
          data: (items) =>
              items.isEmpty ? const _HomeEmpty() : _AlbumGrid(albums: items),
        ),
      ),
    );
  }
}

/// Maps a failure to a user-safe message. Never exposes URLs, credentials, or
/// raw response detail.
String _errorMessage(Object error) {
  if (error is ApiException) {
    return switch (error.failure) {
      ApiFailure.network =>
        "Can't reach your server. Check your connection and try again.",
      ApiFailure.timeout => 'The server took too long to respond. Try again.',
      ApiFailure.unauthorized || ApiFailure.invalidCredentials =>
        'Your saved connection was rejected. Reconnect from Settings.',
      ApiFailure.unsupportedAuth =>
        "This server doesn't support the required sign-in method.",
      ApiFailure.notFound => "The server didn't return any recent albums.",
      ApiFailure.malformedResponse => 'The server sent an unexpected response.',
      ApiFailure.unknown => 'Something went wrong loading your albums.',
    };
  }
  return 'Something went wrong loading your albums.';
}

/// Number of grid columns per responsive breakpoint class, following the
/// design system (compact 2, medium 3–4, expanded 5–6).
int _columnsFor(Breakpoint breakpoint) => switch (breakpoint) {
  Breakpoint.compact => 2,
  Breakpoint.medium => 4,
  Breakpoint.expanded => 6,
};

/// Fixed memory-decode bound (px) for Home covers. Matches the `home-512`
/// variant's request size; constant so it never changes with cell width or
/// device density, which would otherwise churn the image cache.
const int _homeCoverDecodePx = 512;

/// Section header shown above the album content.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Text('Recently added', style: AppTypography.h2),
    );
  }
}

/// The responsive album grid, sized from the available content width.
class _AlbumGrid extends StatelessWidget {
  const _AlbumGrid({required this.albums});

  /// Extra vertical room below each square cover for the title and subtitle.
  static const double _captionHeight = 54;

  final List<HomeAlbum> albums;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('home-grid'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final breakpoint = Breakpoint.fromWidth(constraints.maxWidth);
              final columns = _columnsFor(breakpoint);
              final gap = breakpoint == Breakpoint.compact
                  ? AppSpacing.md
                  : AppSpacing.lg;

              final available =
                  constraints.maxWidth -
                  AppSpacing.md * 2 -
                  gap * (columns - 1);
              final cellWidth = available / columns;

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.lg,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: gap,
                  mainAxisSpacing: gap,
                  mainAxisExtent: cellWidth + _captionHeight,
                ),
                itemCount: albums.length,
                itemBuilder: (context, index) =>
                    _AlbumCard(album: albums[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A single album cell: square artwork above a title and artist subtitle.
class _AlbumCard extends StatelessWidget {
  const _AlbumCard({required this.album});

  final HomeAlbum album;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.borderLg,
      onTap: () => context.push('/album/${album.album.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(aspectRatio: 1, child: _Artwork(cover: album.cover)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            album.album.name,
            style: AppTypography.body,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            album.album.artist ?? 'Unknown artist',
            style: AppTypography.bodySub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Album artwork with a safe fallback. A missing cover or a load failure shows
/// a neutral placeholder so the grid layout never breaks.
///
/// Resolves the canonical `home-512` rendition and hands it to
/// [CachedNetworkImage] with an explicit, secret-free cache key and a fixed
/// 512 px decode bound, so artwork is disk-cached once and reused across every
/// breakpoint and device instead of reloading on resize.
class _Artwork extends StatelessWidget {
  const _Artwork({required this.cover});

  final CoverArtRef? cover;

  @override
  Widget build(BuildContext context) {
    final CoverArtRef? cover = this.cover;
    return ClipRRect(
      borderRadius: AppRadius.borderLg,
      child: cover == null
          ? const _ArtworkFallback()
          : _cachedImage(cover.resolveHome()),
    );
  }

  Widget _cachedImage(CoverArtImage image) {
    return CachedNetworkImage(
      imageUrl: image.url.toString(),
      cacheKey: image.cacheKey,
      fit: BoxFit.cover,
      memCacheWidth: _homeCoverDecodePx,
      memCacheHeight: _homeCoverDecodePx,
      maxWidthDiskCache: _homeCoverDecodePx,
      maxHeightDiskCache: _homeCoverDecodePx,
      placeholder: (context, url) => const _ArtworkFallback(),
      errorWidget: (context, url, error) => const _ArtworkFallback(),
    );
  }
}

/// Neutral cover placeholder used while loading or on artwork failure.
class _ArtworkFallback extends StatelessWidget {
  const _ArtworkFallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceCard,
      child: Center(
        child: Icon(
          Icons.album_outlined,
          color: AppColors.textMuted,
          size: AppSpacing.xl,
        ),
      ),
    );
  }
}

/// Loading state: a pulsing skeleton grid rather than a full-screen spinner.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  static const int _placeholderCount = 12;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('home-loading'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final breakpoint = Breakpoint.fromWidth(constraints.maxWidth);
              final columns = _columnsFor(breakpoint);
              final gap = breakpoint == Breakpoint.compact
                  ? AppSpacing.md
                  : AppSpacing.lg;

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.lg,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: gap,
                  mainAxisSpacing: gap,
                ),
                itemCount: _placeholderCount,
                itemBuilder: (context, index) => const _SkeletonCard(),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A single pulsing placeholder tile.
class _SkeletonCard extends StatefulWidget {
  const _SkeletonCard();

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.ambient,
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(
    begin: 0.35,
    end: 0.7,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: AppRadius.borderLg,
        ),
      ),
    );
  }
}

/// Empty state — an honest "no albums yet", never fabricated content.
class _HomeEmpty extends StatelessWidget {
  const _HomeEmpty();

  @override
  Widget build(BuildContext context) {
    return const EmptyStateScreen(
      key: Key('home-empty'),
      title: 'No albums yet',
      message: 'Albums you add to your Navidrome library will appear here.',
      icon: Icons.library_music_outlined,
    );
  }
}

/// Recoverable error state with a retry action. Retrying reloads the provider;
/// it never clears stored credentials.
class _HomeError extends StatelessWidget {
  const _HomeError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const Key('home-error'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: AppSpacing.xxl,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Could not load your albums',
              style: AppTypography.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: AppTypography.bodySub,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              key: const Key('home-retry'),
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
