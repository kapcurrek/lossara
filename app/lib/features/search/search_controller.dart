import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library/search_providers.dart';
import '../../data/navidrome/cover_art_uri_builder.dart';
import '../../domain/library/search_results.dart';
import '../../domain/navidrome/api_failure.dart';
import 'search_state.dart';
import 'search_view.dart';

/// How long the controller waits after the last keystroke before hitting the
/// server. Exposed as a provider so tests can override it to run deterministically
/// without waiting on a real clock.
final searchDebounceProvider = Provider<Duration>(
  (_) => const Duration(milliseconds: 300),
);

/// Drives the search screen: debounces input, cancels stale responses, and maps
/// results into the sealed [SearchState].
///
/// Fetches through the search repository (never directly from a widget). A
/// monotonically increasing request id guards against a slow response for an
/// older query overwriting a newer one, and is also bumped whenever the query is
/// cleared, so an in-flight response is discarded rather than shown after the box
/// is emptied. A failure surfaces as [SearchFailure]; it never clears stored
/// credentials.
class SearchController extends Notifier<SearchState> {
  Timer? _debounce;
  int _requestId = 0;
  String _query = '';

  @override
  SearchState build() {
    ref.onDispose(() => _debounce?.cancel());
    return const SearchEmpty();
  }

  /// Handle a change to the search field's raw text.
  void onQueryChanged(String raw) {
    _debounce?.cancel();
    final query = raw.trim();
    _query = query;

    // Whitespace-only or empty input never hits the server; also invalidate any
    // in-flight request so its response is ignored if it arrives late.
    if (query.isEmpty) {
      _requestId++;
      state = const SearchEmpty();
      return;
    }

    state = const SearchLoading();
    final debounce = ref.read(searchDebounceProvider);
    _debounce = Timer(debounce, () => _run(query));
  }

  /// Re-run the current query after a failure. No-op when there is no query.
  void retry() {
    final query = _query;
    if (query.isEmpty) return;
    _debounce?.cancel();
    state = const SearchLoading();
    _run(query);
  }

  Future<void> _run(String query) async {
    final requestId = ++_requestId;
    final repository = ref.read(searchRepositoryProvider);

    try {
      final results = await repository.search(query);
      final coverArt = await repository.coverArtUriBuilder();
      if (requestId != _requestId) return; // A newer query superseded this one.

      if (results.isEmpty) {
        state = const SearchNoResults();
        return;
      }
      state = SearchLoaded(_toView(results, coverArt));
    } on ApiException catch (error) {
      if (requestId != _requestId) return;
      state = SearchFailure(error.failure);
    } catch (_) {
      if (requestId != _requestId) return;
      state = const SearchFailure(ApiFailure.unknown);
    }
  }

  /// Pairs each artist and album with a cover-art reference, resolved once for
  /// the whole result set. A missing builder or cover id yields a `null` cover
  /// so the row renders its fallback treatment.
  SearchResultsView _toView(
    SearchResults results,
    CoverArtUriBuilder? coverArt,
  ) {
    CoverArtRef? refFor(String? coverArtId) =>
        (coverArt == null || coverArtId == null)
        ? null
        : CoverArtRef(builder: coverArt, coverArtId: coverArtId);

    return SearchResultsView(
      artists: results.artists
          .map<ArtistResult>(
            (artist) =>
                ArtistResult(artist: artist, cover: refFor(artist.coverArt)),
          )
          .toList(growable: false),
      albums: results.albums
          .map<AlbumResult>(
            (album) => AlbumResult(album: album, cover: refFor(album.coverArt)),
          )
          .toList(growable: false),
      songs: results.songs
          .map<TrackResult>(
            (song) => TrackResult(song: song, cover: refFor(song.coverArt)),
          )
          .toList(growable: false),
    );
  }
}

/// The search controller. Auto-disposed so leaving the screen resets state; the
/// shell keeps the branch mounted while it is the active tab.
final searchControllerProvider =
    NotifierProvider.autoDispose<SearchController, SearchState>(
      SearchController.new,
    );
