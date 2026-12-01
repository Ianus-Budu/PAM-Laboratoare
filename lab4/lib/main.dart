import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'core/network/json_http_client.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/fitness_repository.dart';
import 'data/sources/fitness_remote_source.dart';
import 'domain/repositories/fitness_repository.dart';
import 'domain/use_cases/fitness_use_cases.dart';
import 'logic/home/home_cubit.dart';
import 'presentation/screens/home_screen.dart';

void main() => runApp(
  RepositoryProvider<http.Client>(
    create: (_) => http.Client(),
    dispose: (client) => client.close(),
    child: Builder(
      builder: (context) => FitnessApp(
        repository: RemoteFitnessRepository(
          FitnessRemoteSource(JsonHttpClient(context.read<http.Client>())),
        ),
      ),
    ),
  ),
);

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key, required this.repository});

  final FitnessRepository repository;

  @override
  Widget build(BuildContext context) {
    // Cubit-ul e pus deasupra MaterialApp, ca toate ecranele
    // (Home, detalii program, detalii sală) să aibă acces la aceeași stare.
    return RepositoryProvider.value(
      value: LoadGymDetails(repository),
      child: BlocProvider(
        create: (_) => HomeCubit(LoadFitnessFeed(repository))..load(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Fitness',
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.white,
            colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
