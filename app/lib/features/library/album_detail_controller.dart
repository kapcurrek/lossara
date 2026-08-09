import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library/library_providers.dart';
import '../../data/navidrome/cover_art_uri_builder.dart';
import 'album_detail_view.dart';

/// A single album's detail (metadata + tracks) for the album detail screen.
///
/// Keyed by the album id route parameter. Fetches through the album repository
/// (never directly from a widget), resolves a single cover-art URL builder for
/// the album, and pairs the result with its artwork reference. A failure
/// surfaces as [AsyncError] so the UI can offer retry; it never clears stored
/// credentials.
final albumDetailProvider = FutureProvider.autoDispose
    .family<AlbumDetailView, String>((ref, albumId) async {
      final repository = ref.watch(albumRepositoryProvider);

      final detail = await repository.albumDetail(albumId);
      final coverArt = await repository.coverArtUriBuilder();

      final coverArtId = detail.album.coverArt;
      final cover = (coverArt == null || coverArtId == null)
          ? null
          : CoverArtRef(builder: coverArt, coverArtId: coverArtId);

      return AlbumDetailView(detail: detail, cover: cover);
    });
