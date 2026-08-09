import '../../domain/navidrome/api_failure.dart';
import 'search_view.dart';

/// The state of the search screen, as a sealed set of honest states.
///
/// The five cases map one-to-one onto what § 3.3 requires the UI to
/// distinguish: no query, loading, no result, server failure, and a populated
/// result set.
sealed class SearchState {
  const SearchState();
}

/// No query (or a whitespace-only query): nothing has been requested.
class SearchEmpty extends SearchState {
  const SearchEmpty();
}

/// A query is pending — debouncing or awaiting the server.
class SearchLoading extends SearchState {
  const SearchLoading();
}

/// The server returned matches.
class SearchLoaded extends SearchState {
  const SearchLoaded(this.results);

  final SearchResultsView results;
}

/// The query succeeded but matched nothing.
class SearchNoResults extends SearchState {
  const SearchNoResults();
}

/// The request failed. Carries the non-sensitive [ApiFailure] so the widget can
/// map it to a safe message.
class SearchFailure extends SearchState {
  const SearchFailure(this.failure);

  final ApiFailure failure;
}
