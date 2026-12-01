import '../entities/fitness_data.dart';
import '../entities/gym.dart';

abstract interface class FitnessRepository {
  Future<FitnessData> loadFitnessData();

  /// V3 exposes one shared gym through /feed/details.
  Future<Gym> loadGymDetails();
}
