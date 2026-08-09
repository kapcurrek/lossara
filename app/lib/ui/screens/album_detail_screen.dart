import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/navidrome/cover_art_uri_builder.dart';
import '../../domain/library/album.dart';
import '../../domain/library/album_detail.dart';
import '../../domain/library/channel_label.dart';
import '../../domain/library/duration_format.dart';
import '../../domain/library/quality_label.dart';
import '../../domain/library/song.dart';
import '../../domain/navidrome/api_failure.dart';
import '../../features/library/album_detail_controller.dart';
import '../../features/library/album_detail_view.dart';
import '../../theme/theme.dart';

/// Album detail route — a real album's artwork, metadata, and track list.
///
/// Reads [albumDetailProvider] for the given [albumId] and renders one of four
/// honest states: a loading placeholder, an empty album, a recoverable error
/// with retry, or the album content. Data is fetched through the
/// repository/provider; this widget contains no data-fetching or Subsonic logic
/// itself. Tapping a track does not attempt playback — that arrives with the
/// playback milestone.
class AlbumDetailScreen extends ConsumerWidget {
  const AlbumDetailScreen({required this.albumId, super.key});

  /// Stable album identifier from the route parameter.
  final String albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final album = ref.watch(albumDetailProvider(albumId));

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _TopBar(),
            Expanded(
              child: album.when(
                loading: () => const _DetailLoading(),
                error: (error, _) => _DetailError(
                  message: _errorMessage(error),
                  onRetry: () => ref.invalidate(albumDetailProvider(albumId)),
                ),
                data: (view) => _DetailContent(view: view),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fixed memory-decode bound (px) for the detail cover. Matches the
/// `detail-1024` variant's request size; constant so it never changes with
/// layout or device density, which would otherwise churn the image cache.
const int _detailCoverDecodePx = 1024;

/// Fixed width (logical px) of the track-row duration column. Wide enough for an
/// `h:mm:ss` value in the caption style, so the right edge of the column — and
/// the quality badge to its left — is identical on every row.
const double _durationColumnWidth = 56;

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
      ApiFailure.notFound => 'This album is no longer in your library.',
      ApiFailure.malformedResponse => 'The server sent an unexpected response.',
      ApiFailure.unknown => 'Something went wrong loading this album.',
    };
  }
  return 'Something went wrong loading this album.';
}

/// Persistent top bar with a back action that returns to the preserved library
/// state. Ghost icon button per the design system.
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('album-detail-back'),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back),
            color: AppColors.textSecondary,
            tooltip: 'Back',
          ),
        ],
      ),
    );
  }
}

/// The loaded album: hero header above the track list, in one scroll view.
class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.view});

  final AlbumDetailView view;

  @override
  Widget build(BuildContext context) {
    final AlbumDetail detail = view.detail;
    final songs = detail.songs;

    return ListView.builder(
      key: const Key('album-detail-content'),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      // One header cell plus one cell per track (or a single empty-state cell).
      itemCount: 1 + (songs.isEmpty ? 1 : songs.length),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _Header(album: detail.album, cover: view.cover);
        }
        if (songs.isEmpty) return const _NoTracks();
        return _TrackRow(song: songs[index - 1]);
      },
    );
  }
}

/// Editorial hero: artwork, title, artist, and a single metadata line.
class _Header extends StatelessWidget {
  const _Header({required this.album, required this.cover});

  final Album album;
  final CoverArtRef? cover;

  @override
  Widget build(BuildContext context) {
    final metadata = _metadataLine(album);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: AspectRatio(aspectRatio: 1, child: _Artwork(cover: cover)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            album.name,
            style: AppTypography.display,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            album.artist ?? 'Unknown artist',
            style: AppTypography.bodySub,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (metadata != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              metadata,
              style: AppTypography.caption,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

/// Builds the header metadata line from whatever the server actually provided
/// (year, genre, track count, total duration), or `null` when none is present.
String? _metadataLine(Album album) {
  final parts = <String>[];

  if (album.year != null) parts.add('${album.year}');

  final genre = album.genre;
  if (genre != null && genre.isNotEmpty) parts.add(genre);

  final count = album.songCount;
  if (count != null) parts.add('$count ${count == 1 ? 'track' : 'tracks'}');

  final total = DurationFormat.albumTotal(album.durationSeconds);
  if (total != null) parts.add(total);

  return parts.isEmpty ? null : parts.join(' · ');
}

/// A single track row: number, title, optional quality chip, and duration.
class _TrackRow extends StatelessWidget {
  const _TrackRow({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) {
    final quality = QualityLabel.forSong(song);
    final channels = ChannelLabel.forSong(song);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                song.trackNumber?.toString() ?? '–',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textMuted,
                ),
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      song.title,
                      style: AppTypography.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Surround badge sits immediately right of the title: a
                  // filled Lossara-red pill that stands apart from the neutral
                  // format tag.
                  if (channels != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    _Badge(
                      label: channels,
                      background: AppColors.accentPrimary.withValues(
                        alpha: 0.2,
                      ),
                      foreground: AppColors.textPrimary,
                    ),
                  ],
                ],
              ),
            ),
            if (quality != null) ...[
              const SizedBox(width: AppSpacing.sm),
              _Badge(
                label: quality,
                background: AppColors.surfaceCard,
                foreground: AppColors.textSecondary,
              ),
            ],
            const SizedBox(width: AppSpacing.md),
            // Fixed-width, right-aligned duration so the column's right edge —
            // and therefore the quality badge to its left — stays put across
            // rows regardless of whether a track is m:ss or h:mm:ss.
            SizedBox(
              width: _durationColumnWidth,
              child: Text(
                DurationFormat.track(song.durationSeconds),
                style: AppTypography.caption,
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small source-metadata tag. Colors are explicit so each use sets its own
/// treatment — the neutral format/bitrate tag on a card surface, the surround
/// tag as a filled Lossara-red pill with white text. Non-zero radius per the
/// design system.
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

/// Album artwork with a safe fallback. A missing cover or a load failure shows
/// a neutral placeholder so the header layout never breaks.
///
/// Resolves the canonical `detail-1024` rendition with an explicit, secret-free
/// cache key and a fixed 1024 px decode bound.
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
          : _cachedImage(cover.resolveDetail()),
    );
  }

  Widget _cachedImage(CoverArtImage image) {
    return CachedNetworkImage(
      imageUrl: image.url.toString(),
      cacheKey: image.cacheKey,
      fit: BoxFit.cover,
      memCacheWidth: _detailCoverDecodePx,
      memCacheHeight: _detailCoverDecodePx,
      maxWidthDiskCache: _detailCoverDecodePx,
      maxHeightDiskCache: _detailCoverDecodePx,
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
          size: AppSpacing.xxl,
        ),
      ),
    );
  }
}

/// Loading state: a calm centered pulse rather than a full-screen spinner.
class _DetailLoading extends StatefulWidget {
  const _DetailLoading();

  @override
  State<_DetailLoading> createState() => _DetailLoadingState();
}

class _DetailLoadingState extends State<_DetailLoading>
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
      key: const Key('album-detail-loading'),
      child: FadeTransition(
        opacity: _opacity,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: AspectRatio(
            aspectRatio: 1,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: AppRadius.borderLg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Honest empty state — a real album that has no tracks, never faked content.
class _NoTracks extends StatelessWidget {
  const _NoTracks();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      key: Key('album-detail-empty'),
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Center(
        child: Text(
          'This album has no tracks.',
          style: AppTypography.bodySub,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// Recoverable error state with a retry action. Retrying reloads the provider;
/// it never clears stored credentials.
class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const Key('album-detail-error'),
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
              'Could not load this album',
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
              key: const Key('album-detail-retry'),
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
