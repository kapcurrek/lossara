import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library/library_providers.dart';
import '../../data/navidrome/cover_art_uri_builder.dart';
import 'home_album.dart';

/// Recently-added albums for the Home screen.
///
/// Fetches the newest albums through the album repository (never directly from
/// a widget), resolves a single cover-art URL builder for the batch, and pairs
/// each album with its artwork URL. A failure surfaces as [AsyncError] so the
/// UI can offer retry; it never clears stored credentials.
final recentAlbumsProvider = FutureProvider.autoDispose<List<HomeAlbum>>((
  ref,
) async {
  final repository = ref.watch(albumRepositoryProvider);

  final albums = await repository.recentlyAdded();
  final coverArt = await repository.coverArtUriBuilder();

  return albums
      .map(
        (album) => HomeAlbum(
          album: album,
          cover: (coverArt == null || album.coverArt == null)
              ? null
              : CoverArtRef(builder: coverArt, coverArtId: album.coverArt!),
        ),
      )
      .toList(growable: false);
});
