import 'package:flutter_test/flutter_test.dart';
import 'package:foodfinder/repositories/restaurant_repository.dart';
import 'package:foodfinder/services/api_service.dart';
import 'package:foodfinder/services/storage_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _url = 'https://example.test/restaurants.json';
const _remoteJson =
    '[{"id":"r","name":"Remote place","latitude":40.28,"longitude":-7.5}]';
const _bundledJson =
    '[{"id":"b","name":"Bundled place","latitude":40.28,"longitude":-7.5}]';

ApiService _api(int status, {String body = _remoteJson}) => ApiService(
  url: _url,
  client: MockClient((_) async => http.Response(body, status)),
);

Future<RestaurantRepository> _repo(ApiService api) async {
  final storage = await StorageService.create();
  return RestaurantRepository(
    api: api,
    storage: storage,
    loadBundledJson: () async => _bundledJson,
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('ApiService', () {
    test('returns the body on 200', () async {
      expect(await _api(200).fetchRestaurantsJson(), _remoteJson);
    });

    test('turns 404 and 500 into ApiException', () async {
      expect(_api(404).fetchRestaurantsJson(), throwsA(isA<ApiException>()));
      expect(_api(500).fetchRestaurantsJson(), throwsA(isA<ApiException>()));
    });

    test('turns a network failure into ApiException', () async {
      final api = ApiService(
        url: _url,
        client: MockClient((_) async => throw http.ClientException('down')),
      );
      expect(api.fetchRestaurantsJson(), throwsA(isA<ApiException>()));
    });

    test('is not configured without a URL', () {
      expect(ApiService(url: '').isConfigured, isFalse);
    });
  });

  group('RestaurantRepository (downtime handling)', () {
    test('uses the server when it is up, and saves a cache', () async {
      final repo = await _repo(_api(200));
      final result = await repo.loadRestaurants();
      expect(result.source, DataSource.remote);
      expect(result.restaurants.single.name, 'Remote place');
    });

    test('falls back to the cache when the server is down', () async {
      // First load fills the cache, second load has the server down.
      await (await _repo(_api(200))).loadRestaurants();
      final result = await (await _repo(_api(503))).loadRestaurants();
      expect(result.source, DataSource.cache);
      expect(result.restaurants.single.name, 'Remote place');
    });

    test('falls back to bundled data when there is no cache', () async {
      final result = await (await _repo(_api(503))).loadRestaurants();
      expect(result.source, DataSource.local);
      expect(result.restaurants.single.name, 'Bundled place');
    });

    test('ignores invalid JSON from the server', () async {
      final result = await (await _repo(
        _api(200, body: '{"not":"a list"}'),
      )).loadRestaurants();
      expect(result.source, DataSource.local);
    });
  });
}
