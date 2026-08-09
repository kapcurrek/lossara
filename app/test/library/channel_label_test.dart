import 'package:app/domain/library/channel_label.dart';
import 'package:app/domain/library/song.dart';
import 'package:flutter_test/flutter_test.dart';

Song _song({int? channelCount}) =>
    Song(id: 's', title: 't', channelCount: channelCount);

void main() {
  test('labels recognised surround layouts', () {
    expect(ChannelLabel.forSong(_song(channelCount: 6)), '5.1');
    expect(ChannelLabel.forSong(_song(channelCount: 7)), '6.1');
    expect(ChannelLabel.forSong(_song(channelCount: 8)), '7.1');
  });

  test('mono and stereo get no badge', () {
    expect(ChannelLabel.forSong(_song(channelCount: 1)), isNull);
    expect(ChannelLabel.forSong(_song(channelCount: 2)), isNull);
  });

  test('absent or unrecognised counts return null rather than guessing', () {
    expect(ChannelLabel.forSong(_song()), isNull);
    expect(ChannelLabel.forSong(_song(channelCount: 0)), isNull);
    expect(ChannelLabel.forSong(_song(channelCount: 4)), isNull);
    expect(ChannelLabel.forSong(_song(channelCount: 12)), isNull);
  });
}
