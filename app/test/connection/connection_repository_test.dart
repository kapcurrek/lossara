import 'package:app/data/connection/connection_credentials.dart';
import 'package:app/data/connection/connection_repository.dart';
import 'package:app/domain/connection/connection_failure.dart';
import 'package:app/domain/connection/connection_status.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

const _credentials = ConnectionCredentials(
  serverUrl: 'https://music.example.com',
  username: 'alice',
  password: 'hunter2',
);

void main() {
  test('successful connect persists credentials', () async {
    final store = InMemoryConnectionStore();
    final repository = ConnectionRepository(
      pingDataSource: FakePingDataSource(),
      store: store,
    );

    final result = await repository.connect(_credentials);

    expect(result, isA<ConnectSuccess>());
    expect(store.writeCount, 1);
    expect(store.stored, _credentials);
  });

  test('failed connect persists nothing', () async {
    final store = InMemoryConnectionStore();
    final repository = ConnectionRepository(
      pingDataSource: FakePingDataSource(
        failure: ConnectionFailure.invalidCredentials,
      ),
      store: store,
    );

    final result = await repository.connect(_credentials);

    expect(result, isA<ConnectFailed>());
    expect(
      (result as ConnectFailed).failure,
      ConnectionFailure.invalidCredentials,
    );
    expect(store.writeCount, 0);
    expect(store.stored, isNull);
  });

  test('disconnect clears secure storage', () async {
    final store = InMemoryConnectionStore(_credentials);
    final repository = ConnectionRepository(
      pingDataSource: FakePingDataSource(),
      store: store,
    );

    await repository.disconnect();

    expect(store.clearCount, 1);
    expect(store.stored, isNull);
  });

  test('loadSaved returns Connected after a restart', () async {
    // A fresh repository instance over a store that already holds credentials
    // simulates loading persisted state on the next app launch.
    final store = InMemoryConnectionStore(_credentials);
    final repository = ConnectionRepository(
      pingDataSource: FakePingDataSource(),
      store: store,
    );

    final status = await repository.loadSaved();

    expect(status, isA<Connected>());
    expect((status as Connected).serverUrl, _credentials.serverUrl);
    expect(status.username, _credentials.username);
  });

  test('loadSaved returns Disconnected when nothing is stored', () async {
    final repository = ConnectionRepository(
      pingDataSource: FakePingDataSource(),
      store: InMemoryConnectionStore(),
    );

    expect(await repository.loadSaved(), isA<Disconnected>());
  });

  test('only the credentials are persisted — no salt is stored', () async {
    // The persisted object is exactly the input credentials; there is no salt
    // field on the persistence contract, so a salt can never be written.
    final store = InMemoryConnectionStore();
    final repository = ConnectionRepository(
      pingDataSource: FakePingDataSource(),
      store: store,
    );

    await repository.connect(_credentials);

    expect(store.stored, _credentials);
    expect(store.stored!.password, 'hunter2');
  });
}
