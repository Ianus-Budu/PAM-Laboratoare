import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/workout_filter.dart';
import '../../domain/use_cases/fitness_use_cases.dart';
import 'home_state.dart';

export 'home_state.dart';

/// Gestionează starea ecranului Home și a paginilor de detalii:
/// încărcare date, căutare, filtrare, sortare și favorite.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._loadFeed) : super(const HomeState());

  final LoadFitnessFeed _loadFeed;

  /// Încarcă asincron datele din JSON: Loading -> Success / Empty / Error.
  Future<void> load() async {
    if (state.status == HomeStatus.loading) return;
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final data = await _loadFeed();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: data.programs.isEmpty ? HomeStatus.empty : HomeStatus.success,
          data: data,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HomeStatus.error,
          errorMessage:
              'Could not load workouts. Check your connection and try again.',
        ),
      );
    }
  }

  void search(String query) => emit(state.copyWith(query: query));

  void selectFilter(String filterId) =>
      emit(state.copyWith(filterId: filterId));

  void changeSort(ProgramSort sort) => emit(state.copyWith(sort: sort));

  void toggleFavorite(String programId) {
    final favorites = Set<String>.of(state.favoriteIds);
    if (!favorites.remove(programId)) favorites.add(programId);
    emit(state.copyWith(favoriteIds: favorites));
  }

  void toggleFavoritesOnly() =>
      emit(state.copyWith(favoritesOnly: !state.favoritesOnly));

  /// Resetează căutarea, filtrul și "doar favorite".
  void clearFilters() => emit(
    state.copyWith(
      query: '',
      filterId: WorkoutFilter.allId,
      favoritesOnly: false,
    ),
  );
}
