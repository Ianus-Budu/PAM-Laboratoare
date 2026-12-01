import '../../domain/entities/daily_challenge.dart';
import '../../domain/entities/featured_plan.dart';
import '../../domain/entities/fitness_data.dart';
import '../../domain/entities/gym.dart';
import '../../domain/entities/home_header.dart';
import '../../domain/entities/workout_filter.dart';
import '../../domain/entities/workout_program.dart';

typedef JsonObject = Map<String, dynamic>;

class FitnessFeedDto {
  FitnessFeedDto.fromJson(JsonObject json)
    : header = _object(json, 'header'),
      challenge = _object(json, 'todaysChallenge'),
      plans = _list(json, 'featuredPlans'),
      workouts = _object(json, 'workoutPrograms');

  final JsonObject header;
  final JsonObject challenge;
  final List<JsonObject> plans;
  final JsonObject workouts;

  JsonObject toJson() => {
    'header': header,
    'todaysChallenge': challenge,
    'featuredPlans': plans,
    'workoutPrograms': workouts,
  };

  FitnessData toEntity() {
    final filters = _list(workouts, 'filters').map(_workoutFilter).toList();
    final filterIds = filters.map((filter) => filter.id);
    return FitnessData(
      header: _homeHeader(header),
      challenge: _dailyChallenge(challenge),
      featuredPlans: plans.map(_featuredPlan).toList(),
      filters: filters,
      programs: _list(
        workouts,
        'items',
      ).map((json) => _workoutProgram(json, filterIds: filterIds)).toList(),
    );
  }
}

class GymDetailsDto {
  GymDetailsDto.fromJson(JsonObject json)
    : gym = _object(json, 'gym'),
      actions = _object(json, 'actions');

  final JsonObject gym;
  final JsonObject actions;

  JsonObject toJson() => {'gym': gym, 'actions': actions};

  Gym toEntity() => _gym(gym, actions);
}

JsonObject _object(JsonObject json, String key) => json[key] as JsonObject;

List<JsonObject> _list(JsonObject json, String key) =>
    (json[key] as List<dynamic>).cast<JsonObject>();

Amenity _amenity(Map<String, dynamic> json) {
  return Amenity(id: json['id'] as String, name: json['name'] as String? ?? '');
}

DailyChallenge _dailyChallenge(Map<String, dynamic> json) {
  final completed = (json['completed'] as num?)?.toInt() ?? 0;
  final total = (json['total'] as num?)?.toInt() ?? 0;
  return DailyChallenge(
    title: json['title'] as String? ?? '',
    activity: json['activity'] as String? ?? '',
    completed: completed,
    total: total,
    // dacă lipsește progress îl calculăm din completed / total
    progress:
        (json['progress'] as num?)?.toDouble() ??
        (total == 0 ? 0 : completed / total),
  );
}

FeaturedPlan _featuredPlan(Map<String, dynamic> json) {
  return FeaturedPlan(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    duration: json['duration'] as String? ?? '',
    frequency: json['frequency'] as String? ?? '',
    actionLabel: json['actionLabel'] as String? ?? 'Start Now',
    imageUrl: json['imageUrl'] as String? ?? '',
  );
}

Gym _gym(JsonObject gym, JsonObject actions) {
  final pricing = gym['pricing'] as Map<String, dynamic>? ?? {};
  final reserve = actions['reserve'] as Map<String, dynamic>? ?? {};

  return Gym(
    id: gym['id'] as String,
    name: gym['name'] as String? ?? '',
    location: gym['location'] as String? ?? '',
    heroImageUrl: gym['heroImageUrl'] as String? ?? '',
    rating: (gym['rating'] as num?)?.toDouble() ?? 0,
    reviewCount: (gym['reviewCount'] as num?)?.toInt() ?? 0,
    description: gym['description'] as String? ?? '',
    amenities: (gym['amenities'] as List<dynamic>? ?? [])
        .map((e) => _amenity(e as Map<String, dynamic>))
        .toList(),
    price: (pricing['amount'] as num?)?.toDouble() ?? 0,
    pricePeriod: pricing['period'] as String? ?? '',
    currency: pricing['currency'] as String? ?? 'USD',
    reserveLabel: reserve['label'] as String? ?? 'Reserve',
    reserveEnabled: reserve['enabled'] as bool? ?? true,
  );
}

HomeHeader _homeHeader(Map<String, dynamic> json) {
  final notification = json['notification'] as Map<String, dynamic>? ?? {};
  return HomeHeader(
    date: json['date'] as String? ?? '',
    greeting: json['greeting'] as String? ?? '',
    hasUnreadNotifications: notification['hasUnread'] as bool? ?? false,
  );
}

WorkoutFilter _workoutFilter(Map<String, dynamic> json) {
  return WorkoutFilter(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
  );
}

WorkoutProgram _workoutProgram(
  Map<String, dynamic> json, {
  Iterable<String> filterIds = const [],
}) {
  final title = json['title'] as String? ?? '';
  return WorkoutProgram(
    id: json['id'] as String,
    title: title,
    calories: (json['calories'] as num?)?.toInt() ?? 0,
    durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
    isPro: json['isPro'] as bool? ?? false,
    imageUrl: json['imageUrl'] as String? ?? '',
    category: json['category'] as String? ?? _guessCategory(title, filterIds),
  );
}

String _guessCategory(String title, Iterable<String> filterIds) {
  final lower = title.toLowerCase();
  for (final id in filterIds) {
    if (id != 'all' && lower.contains(id)) return id;
  }
  return 'strength';
}
