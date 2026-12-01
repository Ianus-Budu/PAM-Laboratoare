import 'dart:convert';
import 'dart:io';

import 'package:fitness_app_lab3/core/network/json_http_client.dart';
import 'package:fitness_app_lab3/data/models/fitness_dto.dart';
import 'package:fitness_app_lab3/data/repositories/fitness_repository.dart';
import 'package:fitness_app_lab3/data/sources/fitness_remote_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final sample = jsonDecode(
    File('assets/data/fitness_data.json').readAsStringSync(),
  ) as JsonObject;

  RemoteFitnessRepository repository(
    Future<http.Response> Function(http.Request) handler,
  ) => RemoteFitnessRepository(
    FitnessRemoteSource(JsonHttpClient(MockClient(handler))),
  );

  test('GET feed and shared gym details with the V3 response shapes', () async {
    final paths = <String>[];
    final remote = repository((request) async {
      expect(request.method, 'GET');
      expect(request.url.host, 'test-api-jlbn.onrender.com');
      expect(request.url.query, isEmpty);
      paths.add(request.url.path);
      final fixtureKey = request.url.path.endsWith('/details')
          ? 'fitnessGymDetailsPage'
          : 'fitnessHomePage';
      return http.Response(jsonEncode(sample[fixtureKey]), 200);
    });

    final feed = await remote.loadFitnessData();
    final gym = await remote.loadGymDetails();
    expect(paths, ['/lab2026/v3/feed', '/lab2026/v3/feed/details']);
    expect(feed.programs.first.title, 'Yoga');
    expect(gym.name, 'Mid City Gym Training');
  });

  test('rejects HTTP failures before attempting JSON parsing', () async {
    final remote = repository((_) async => http.Response('Unavailable', 503));
    await expectLater(
      remote.loadFitnessData(),
      throwsA(
        isA<HttpResponseException>().having((e) => e.statusCode, 'status', 503),
      ),
    );
  });

  test('rejects a malformed response', () async {
    final remote = repository((_) async => http.Response('not JSON', 200));
    await expectLater(remote.loadGymDetails(), throwsFormatException);
  });
}
