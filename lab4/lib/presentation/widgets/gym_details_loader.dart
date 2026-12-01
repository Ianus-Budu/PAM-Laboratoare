import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/gym.dart';
import '../../domain/use_cases/fitness_use_cases.dart';
import 'state_views.dart';

/// Loads the shared gym once per route, with an explicit retry on failure.
class GymDetailsLoader extends StatefulWidget {
  const GymDetailsLoader({super.key, required this.builder});

  final Widget Function(Gym gym) builder;

  @override
  State<GymDetailsLoader> createState() => _GymDetailsLoaderState();
}

class _GymDetailsLoaderState extends State<GymDetailsLoader> {
  Future<Gym>? _request;

  Future<Gym> _load() => context.read<LoadGymDetails>()();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Gym>(
      future: _request ??= _load(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData) {
          return widget.builder(snapshot.requireData);
        }
        return Scaffold(
          appBar: AppBar(backgroundColor: AppColors.white),
          body: snapshot.connectionState == ConnectionState.done
              ? MessageView.error(
                  message: 'Could not load gym details. Check your connection and try again.',
                  onAction: () => setState(() => _request = _load()),
                )
              : const LoadingView(message: 'Loading gym...'),
        );
      },
    );
  }
}
