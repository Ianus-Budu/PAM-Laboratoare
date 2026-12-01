import '../entities/fitness_data.dart';
import '../entities/gym.dart';
import '../repositories/fitness_repository.dart';

class LoadFitnessFeed {
  const LoadFitnessFeed(this._repository);

  final FitnessRepository _repository;

  Future<FitnessData> call() => _repository.loadFitnessData();
}

class LoadGymDetails {
  const LoadGymDetails(this._repository);

  final FitnessRepository _repository;

  Future<Gym> call() => _repository.loadGymDetails();
}
