import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive_ce.dart';

import 'app.dart';
import 'features/pantry/data/datasources/pantry_local_datasource.dart';
import 'features/pantry/data/repositories/pantry_repository_impl.dart';
import 'features/pantry/presentation/cubit/pantry_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(migrateWithBackup: true),
  );

  final localDataSource = PantryLocalDataSourceImpl(
    hive: Hive,
    secureStorage: secureStorage,
  );

  final repository = PantryRepositoryImpl(localDataSource: localDataSource);

  runApp(
    BlocProvider<PantryCubit>(
      create: (_) => PantryCubit(repository: repository)..loadItems(),
      child: const PantryPalApp(),
    ),
  );
}
