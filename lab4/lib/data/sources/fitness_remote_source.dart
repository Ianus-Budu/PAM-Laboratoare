import '../../core/network/json_http_client.dart';
import '../models/fitness_dto.dart';

class FitnessRemoteSource {
  const FitnessRemoteSource(this._client);

  final JsonHttpClient _client;

  static final _feed = Uri.https(
    'test-api-jlbn.onrender.com',
    '/lab2026/v3/feed',
  );
  static final _details = _feed.replace(path: '${_feed.path}/details');

  Future<FitnessFeedDto> loadFeed() async =>
      FitnessFeedDto.fromJson(await _client.get(_feed));

  Future<GymDetailsDto> loadDetails() async =>
      GymDetailsDto.fromJson(await _client.get(_details));
}
