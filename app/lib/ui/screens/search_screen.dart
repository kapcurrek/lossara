import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/navidrome/cover_art_uri_builder.dart';
import '../../domain/library/channel_label.dart';
import '../../domain/library/quality_label.dart';
import '../../domain/library/song.dart';
import '../../domain/navidrome/api_failure.dart';
import '../../features/search/search_controller.dart';
import '../../features/search/search_state.dart';
import '../../features/search/search_view.dart';
import '../../theme/theme.dart';
import 'empty_state_screen.dart';

/// Search route — find artists, albums, and tracks in the connected library.
///
/// Reads [searchControllerProvider] and renders one of five honest states: an
/// empty-query prompt, a loading indicator, a "no results" message, a
/// recoverable error with retry, or grouped result sections. Input is debounced
/// and stale responses are discarded by the controller; this widget contains no
/// data-fetching or Subsonic logic itself. Album results navigate to the
/// existing album detail route; artists and tracks are display-only until their
/// screens exist.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider);
    final controller = ref.read(searchControllerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SearchField(
              controller: _field,
              onChanged: controller.onQueryChanged,
            ),
            Expanded(
              child: switch (state) {
                SearchEmpty() => const _SearchPrompt(),
                SearchLoading() => const _SearchLoading(),
                SearchNoResults() => _SearchNoResults(
                  query: _field.text.trim(),
                ),
                SearchFailure(:final failure) => _SearchError(
                  message: _errorMessage(failure),
                  onRetry: controller.retry,
                ),
                SearchLoaded(:final results) => _Results(results: results),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Fixed memory-decode bound (px) for result thumbnails. Matches the
/// `search-256` request rendition; constant so it never changes with layout or
/// device density, which would otherwise churn the image cache.
const int _thumbDecodePx = 256;

/// Maps a failure to a user-safe message. Never exposes URLs, credentials, or
/// raw response detail.
String _errorMessage(ApiFailure failure) => switch (failure) {
  ApiFailure.network =>
    "Can't reach your server. Check your connection and try again.",
  ApiFailure.timeout => 'The server took too long to respond. Try again.',
  ApiFailure.unauthorized || ApiFailure.invalidCredentials =>
    'Your saved connection was rejected. Reconnect from Settings.',
  ApiFailure.unsupportedAuth =>
    "This server doesn't support the required sign-in method.",
  ApiFailure.notFound => 'The server could not complete your search.',
  ApiFailure.malformedResponse => 'The server sent an unexpected response.',
  ApiFailure.unknown => 'Something went wrong with your search.',
};

/// The search input. Elevated field with a non-zero radius and an accent focus
/// border, per the design system's input treatment.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: TextField(
        key: const Key('search-field'),
        controller: controller,
        onChanged: onChanged,
        autofocus: true,
        textInputAction: TextInputAction.search,
        style: AppTypography.body,
        cursorColor: AppColors.accentPrimary,
        decoration: InputDecoration(
          hintText: 'Search artists, albums, tracks',
          hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
          prefixIcon: const Icon(
            Icons.search_outlined,
            color: AppColors.textMuted,
          ),
          filled: true,
          fillColor: AppColors.bgElevated,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          border: OutlineInputBorder(
            borderRadius: AppRadius.borderMd,
            borderSide: const BorderSide(color: AppColors.borderDefault),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.borderMd,
            borderSide: const BorderSide(color: AppColors.borderDefault),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppRadius.borderMd,
            borderSide: const BorderSide(color: AppColors.accentPrimary),
          ),
        ),
      ),
    );
  }
}

/// Empty-query prompt — no request has been made yet.
class _SearchPrompt extends StatelessWidget {
  const _SearchPrompt();

  @override
  Widget build(BuildContext context) {
    return const EmptyStateScreen(
      key: Key('search-empty'),
      title: 'Search your library',
      message: 'Find artists, albums, and tracks on your Navidrome server.',
      icon: Icons.search_outlined,
    );
  }
}

/// Loading state — a calm pulse rather than a full-screen spinner.
class _SearchLoading extends StatefulWidget {
  const _SearchLoading();

  @override
  State<_SearchLoading> createState() => _SearchLoadingState();
}

class _SearchLoadingState extends State<_SearchLoading>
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
    return Center(
      key: const Key('search-loading'),
      child: FadeTransition(
        opacity: _opacity,
        child: Text('Searching…', style: AppTypography.bodySub),
      ),
    );
  }
}

/// Honest "no results" state.
class _SearchNoResults extends StatelessWidget {
  const _SearchNoResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return EmptyStateScreen(
      key: const Key('search-no-results'),
      title: 'No results',
      message: query.isEmpty
          ? 'Nothing in your library matched your search.'
          : 'Nothing in your library matched “$query”.',
      icon: Icons.search_off_outlined,
    );
  }
}

/// Recoverable error state with a retry action. Retrying re-runs the current
/// query; it never clears stored credentials.
class _SearchError extends StatelessWidget {
  const _SearchError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const Key('search-error'),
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
              'Could not complete your search',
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
              key: const Key('search-retry'),
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grouped result sections: artists, then albums, then tracks. A section is
/// rendered only when it has matches.
class _Results extends StatelessWidget {
  const _Results({required this.results});

  final SearchResultsView results;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('search-results'),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (results.artists.isNotEmpty) ...[
          const _SectionHeader('Artists'),
          for (final result in results.artists) _ArtistRow(result: result),
        ],
        if (results.albums.isNotEmpty) ...[
          const _SectionHeader('Albums'),
          for (final result in results.albums) _AlbumRow(result: result),
        ],
        if (results.songs.isNotEmpty) ...[
          const _SectionHeader('Tracks'),
          for (final result in results.songs) _TrackRow(result: result),
        ],
      ],
    );
  }
}

/// A group label above a run of result rows.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Text(
        title,
        style: AppTypography.label.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

/// An artist result. Display-only until an artist detail screen exists.
class _ArtistRow extends StatelessWidget {
  const _ArtistRow({required this.result});

  final ArtistResult result;

  @override
  Widget build(BuildContext context) {
    final count = result.artist.albumCount;
    final subtitle = count == null
        ? null
        : '$count ${count == 1 ? 'album' : 'albums'}';
    return _ResultRow(
      thumb: _Thumb(cover: result.cover, fallbackIcon: Icons.person_outline),
      title: result.artist.name,
      subtitle: subtitle,
    );
  }
}

/// An album result. Navigates to the existing album detail route.
class _AlbumRow extends StatelessWidget {
  const _AlbumRow({required this.result});

  final AlbumResult result;

  @override
  Widget build(BuildContext context) {
    final album = result.album;
    return _ResultRow(
      key: Key('search-album-${album.id}'),
      thumb: _Thumb(cover: result.cover, fallbackIcon: Icons.album_outlined),
      title: album.name,
      subtitle: album.artist,
      onTap: () => context.push('/album/${album.id}'),
    );
  }
}

/// A track result. Display-only until playback exists; shows the track's album
/// artwork and artist, a surround badge inline beside the title, and a
/// source-format tag on the right — matching the album-detail track list.
class _TrackRow extends StatelessWidget {
  const _TrackRow({required this.result});

  final TrackResult result;

  @override
  Widget build(BuildContext context) {
    final song = result.song;
    final format = QualityLabel.forSong(song);
    return _ResultRow(
      thumb: _Thumb(
        cover: result.cover,
        fallbackIcon: Icons.music_note_outlined,
      ),
      title: song.title,
      titleBadge: _surroundBadge(song),
      subtitle: song.artist,
      trailing: format == null
          ? null
          : _Badge(
              label: format,
              background: AppColors.surfaceCard,
              foreground: AppColors.textSecondary,
            ),
    );
  }
}

/// A filled Lossara-red surround pill for a multichannel track (4+ channels),
/// matching the album-detail track list. Returns `null` for mono, stereo, or an
/// absent channel count. Source-only — never an output/playback claim.
Widget? _surroundBadge(Song song) {
  final channels = song.channelCount;
  if (channels == null || channels < 4) return null;
  // Reuse the shared surround labels (5.1/6.1/7.1) where they apply; name the
  // remaining 4- and 5-channel layouts as `N.0`.
  final label = ChannelLabel.forSong(song) ?? '$channels.0';
  return _Badge(
    label: label,
    background: AppColors.accentPrimary.withValues(alpha: 0.2),
    foreground: AppColors.textPrimary,
  );
}

/// Small source-metadata tag with a non-zero radius per the design system.
class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.borderSm,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          label,
          style: AppTypography.label.copyWith(color: foreground),
        ),
      ),
    );
  }
}

/// Shared flat result row: a leading thumbnail, a title, an optional subtitle,
/// and an optional tap target. Min height 48px per the design system's list
/// rules; no card wrapper.
class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.thumb,
    required this.title,
    this.titleBadge,
    this.subtitle,
    this.trailing,
    this.onTap,
    super.key,
  });

  final Widget thumb;
  final String title;

  /// Optional badge shown inline, immediately right of the title (e.g. a
  /// surround pill), matching the album-detail track list.
  final Widget? titleBadge;
  final String? subtitle;

  /// Optional widget shown at the row's trailing edge (e.g. a format tag),
  /// before the navigation chevron.
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final titleBadge = this.titleBadge;
    final subtitle = this.subtitle;
    final trailing = this.trailing;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              SizedBox(width: 48, height: 48, child: thumb),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: AppTypography.body,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (titleBadge != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          titleBadge,
                        ],
                      ],
                    ),
                    if (subtitle != null && subtitle.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        subtitle,
                        style: AppTypography.bodySub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.sm),
                trailing,
              ],
              if (onTap != null) ...[
                const SizedBox(width: AppSpacing.sm),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textMuted,
                  size: AppSpacing.lg,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A cover-art thumbnail with a safe fallback. Reuses the shared Home rendition
/// and an explicit, secret-free cache key.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.cover, required this.fallbackIcon});

  final CoverArtRef? cover;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final cover = this.cover;
    return ClipRRect(
      borderRadius: AppRadius.borderSm,
      child: cover == null
          ? _ThumbFallback(icon: fallbackIcon)
          : _cachedImage(cover.resolveSearch(), fallbackIcon),
    );
  }

  Widget _cachedImage(CoverArtImage image, IconData fallbackIcon) {
    return CachedNetworkImage(
      imageUrl: image.url.toString(),
      cacheKey: image.cacheKey,
      fit: BoxFit.cover,
      memCacheWidth: _thumbDecodePx,
      memCacheHeight: _thumbDecodePx,
      placeholder: (context, url) => _ThumbFallback(icon: fallbackIcon),
      errorWidget: (context, url, error) => _ThumbFallback(icon: fallbackIcon),
    );
  }
}

/// Neutral thumbnail placeholder used while loading, on failure, or when no
/// cover reference exists.
class _ThumbFallback extends StatelessWidget {
  const _ThumbFallback({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.borderSm,
      child: ColoredBox(
        color: AppColors.surfaceCard,
        child: Center(
          child: Icon(icon, color: AppColors.textMuted, size: AppSpacing.lg),
        ),
      ),
    );
  }
}
