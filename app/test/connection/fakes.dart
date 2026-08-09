import 'package:app/data/connection/connection_credentials.dart';
import 'package:app/data/connection/connection_repository.dart';
import 'package:app/data/connection/connection_secure_store.dart';
import 'package:app/data/connection/navidrome_ping_data_source.dart';
import 'package:app/data/connection/salt_generator.dart';
import 'package:app/domain/connection/connection_failure.dart';
import 'package:app/domain/connection/connection_status.dart';

/// In-memory [ConnectionStore] with call counters for assertions.
class InMemoryConnectionStore implements ConnectionStore {
  InMemoryConnectionStore([this._stored]);

  ConnectionCredentials? _stored;
  int writeCount = 0;
  int clearCount = 0;

  ConnectionCredentials? get stored => _stored;

  @override
  Future<ConnectionCredentials?> read() async => _stored;

  @override
  Future<void> write(ConnectionCredentials credentials) async {
    _stored = credentials;
    writeCount++;
  }

  @override
  Future<void> clear() async {
    _stored = null;
    clearCount++;
  }
}

/// Deterministic salt source yielding a fixed, cycling sequence so tests can
/// assert exact tokens and verify a fresh salt is used per request.
class SequenceSaltGenerator implements SaltGenerator {
  SequenceSaltGenerator([
    this._salts = const ['salt0', 'salt1', 'salt2', 'salt3'],
  ]);

  final List<String> _salts;
  final List<String> issued = [];
  int _index = 0;

  @override
  String nextSalt() {
    final salt = _salts[_index % _salts.length];
    _index++;
    issued.add(salt);
    return salt;
  }
}

/// Always returns the same salt — used with a known MD5 test vector.
class FixedSaltGenerator implements SaltGenerator {
  FixedSaltGenerator(this.salt);

  final String salt;

  @override
  String nextSalt() => salt;
}

/// Fake ping source returning a preset outcome; records the last credentials.
class FakePingDataSource implements PingDataSource {
  FakePingDataSource({this.failure});

  ConnectionFailure? failure;
  ConnectionCredentials? lastCredentials;
  int pingCount = 0;

  @override
  Future<ConnectionFailure?> ping(ConnectionCredentials credentials) async {
    pingCount++;
    lastCredentials = credentials;
    return failure;
  }
}

/// Fake repository for widget tests — no network, no storage.
class FakeConnectionRepository extends ConnectionRepository {
  FakeConnectionRepository({required this.result, this.saved})
    : super(
        pingDataSource: FakePingDataSource(),
        store: InMemoryConnectionStore(),
      );

  final ConnectResult result;
  final ConnectionStatus? saved;

  int connectCount = 0;
  ConnectionCredentials? lastCredentials;

  @override
  Future<ConnectionStatus> loadSaved() async => saved ?? const Disconnected();

  @override
  Future<ConnectResult> connect(ConnectionCredentials credentials) async {
    connectCount++;
    lastCredentials = credentials;
    return result;
  }

  @override
  Future<void> disconnect() async {}
}
