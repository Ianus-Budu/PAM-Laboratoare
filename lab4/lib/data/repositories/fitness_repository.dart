import '../../domain/entities/fitness_data.dart';
import '../../domain/entities/gym.dart';
import '../../domain/repositories/fitness_repository.dart';
import '../sources/fitness_remote_source.dart';

class RemoteFitnessRepository implements FitnessRepository {
  const RemoteFitnessRepository(this._source);

  final FitnessRemoteSource _source;

  @override
  Future<FitnessData> loadFitnessData() async =>
      (await _source.loadFeed()).toEntity();

  @override
  Future<Gym> loadGymDetails() async =>
      (await _source.loadDetails()).toEntity();
}
