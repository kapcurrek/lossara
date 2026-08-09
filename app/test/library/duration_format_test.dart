import 'package:app/domain/library/duration_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DurationFormat.track', () {
    test('formats sub-hour lengths as m:ss with zero-padded seconds', () {
      expect(DurationFormat.track(0), '0:00');
      expect(DurationFormat.track(5), '0:05');
      expect(DurationFormat.track(65), '1:05');
      expect(DurationFormat.track(247), '4:07');
      expect(DurationFormat.track(599), '9:59');
    });

    test('formats hour-plus lengths as h:mm:ss', () {
      expect(DurationFormat.track(3600), '1:00:00');
      expect(DurationFormat.track(3725), '1:02:05');
    });

    test('returns a stable placeholder for null or negative input', () {
      expect(DurationFormat.track(null), '--:--');
      expect(DurationFormat.track(-1), '--:--');
    });
  });

  group('DurationFormat.albumTotal', () {
    test('formats minute-only and hour-plus totals', () {
      expect(DurationFormat.albumTotal(59), '59 sec');
      expect(DurationFormat.albumTotal(60), '1 min');
      expect(DurationFormat.albumTotal(2880), '48 min');
      expect(DurationFormat.albumTotal(3600), '1 hr');
      expect(DurationFormat.albumTotal(3720), '1 hr 2 min');
    });

    test(
      'returns null for null or negative input so the caller can omit it',
      () {
        expect(DurationFormat.albumTotal(null), isNull);
        expect(DurationFormat.albumTotal(-5), isNull);
      },
    );
  });
}
