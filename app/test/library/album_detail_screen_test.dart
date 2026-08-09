import 'dart:async';

import 'package:app/domain/library/album.dart';
import 'package:app/domain/library/album_detail.dart';
import 'package:app/domain/library/song.dart';
import 'package:app/domain/navidrome/api_failure.dart';
import 'package:app/features/library/album_detail_controller.dart';
import 'package:app/features/library/album_detail_view.dart';
import 'package:app/ui/screens/album_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _albumId = 'al-1';

AlbumDetailView _view({
  String name = 'Nightfall',
  String? artist = 'Someone',
  int? year = 2021,
  String? genre = 'Ambient',
  int? durationSeconds = 500,
  List<Song>? songs,
}) => AlbumDetailView(
  detail: AlbumDetail(
    album: Album(
      id: _albumId,
      name: name,
      artist: artist,
      year: year,
      genre: genre,
      songCount: songs?.length,
      durationSeconds: durationSeconds,
    ),
    songs:
        songs ??
        const [
          Song(
            id: 's-1',
            title: 'First',
            trackNumber: 1,
            durationSeconds: 247,
            suffix: 'flac',
            bitDepth: 24,
            samplingRate: 96000,
          ),
        ],
  ),
);

Widget _harness(FutureOr<AlbumDetailView> Function(Ref ref) create) =>
    ProviderScope(
      overrides: [albumDetailProvider(_albumId).overrideWith(create)],
      child: const MaterialApp(home: AlbumDetailScreen(albumId: _albumId)),
    );

void main() {
  testWidgets('shows the loading placeholder while the album loads', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness((ref) => Completer<AlbumDetailView>().future),
    );
    await tester.pump();

    expect(find.byKey(const Key('album-detail-loading')), findsOneWidget);
    expect(find.byKey(const Key('album-detail-content')), findsNothing);
  });

  testWidgets('renders real album metadata and track rows', (tester) async {
    await tester.pumpWidget(_harness((ref) async => _view()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('album-detail-content')), findsOneWidget);
    expect(find.text('Nightfall'), findsOneWidget);
    expect(find.text('Someone'), findsOneWidget);
    // Header metadata line: year · genre · tracks · total.
    expect(find.textContaining('Ambient'), findsOneWidget);
    // Track row: title, track number, source-quality chip, duration.
    expect(find.text('First'), findsOneWidget);
    expect(find.text('4:07'), findsOneWidget);
    expect(find.text('FLAC · 24/96'), findsOneWidget);
  });

  testWidgets('long track titles truncate without breaking the row', (
    tester,
  ) async {
    const longTitle =
        'An Extraordinarily Long Track Title That Should Truncate Rather Than '
        'Wrap Onto A Second Line And Break The Row Layout Entirely';
    await tester.pumpWidget(
      _harness(
        (ref) async => _view(
          songs: const [Song(id: 's-1', title: longTitle, trackNumber: 1)],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final title = tester.widget<Text>(find.text(longTitle));
    expect(title.maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows an honest empty state for an album with no tracks', (
    tester,
  ) async {
    await tester.pumpWidget(_harness((ref) async => _view(songs: const [])));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('album-detail-empty')), findsOneWidget);
    expect(find.text('This album has no tracks.'), findsOneWidget);
  });

  testWidgets('shows a recoverable error with a working retry', (tester) async {
    var shouldFail = true;
    await tester.pumpWidget(
      _harness((ref) async {
        if (shouldFail) throw const ApiException(ApiFailure.notFound);
        return _view();
      }),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('album-detail-error')), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.byKey(const Key('album-detail-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('album-detail-error')), findsNothing);
    expect(find.byKey(const Key('album-detail-content')), findsOneWidget);
  });

  testWidgets('a surround track shows a red channel badge by the title', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        (ref) async => _view(
          songs: const [
            Song(
              id: 's-1',
              title: 'Immersive',
              trackNumber: 1,
              channelCount: 6,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    // White label on a translucent Lossara-red pill (20% tint).
    final badge = tester.widget<Text>(find.text('5.1'));
    expect(badge.style?.color, const Color(0xFFF5F5F7)); // text primary

    final box = tester.widget<DecoratedBox>(
      find
          .ancestor(of: find.text('5.1'), matching: find.byType(DecoratedBox))
          .first,
    );
    expect(
      (box.decoration as BoxDecoration).color,
      const Color(0xFFE63946).withValues(alpha: 0.2),
    );
  });

  testWidgets('a stereo track shows no channel badge', (tester) async {
    await tester.pumpWidget(
      _harness(
        (ref) async => _view(
          songs: const [
            Song(id: 's-1', title: 'Plain', trackNumber: 1, channelCount: 2),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('5.1'), findsNothing);
    expect(find.text('7.1'), findsNothing);
  });

  testWidgets('a track with no quality metadata renders no chip', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        (ref) async => _view(
          songs: const [
            Song(id: 's-1', title: 'Bare', trackNumber: 1, durationSeconds: 60),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bare'), findsOneWidget);
    expect(find.text('1:00'), findsOneWidget);
    // No source quality was reported, so no chip text is invented.
    expect(find.textContaining('kbps'), findsNothing);
    expect(find.textContaining('FLAC'), findsNothing);
  });
}
