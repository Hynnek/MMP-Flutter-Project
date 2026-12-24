import 'package:bungkus_lagi/ai/ai_bloc.dart';
import 'package:bungkus_lagi/firebase_options.dart';
import 'package:bungkus_lagi/firestore_service.dart';
import 'package:bungkus_lagi/food/food_bloc.dart';
import 'package:bungkus_lagi/food/food_event.dart';
import 'package:bungkus_lagi/location/location_bloc.dart';
import 'package:bungkus_lagi/location/location_event.dart';
import 'package:bungkus_lagi/repositories/food_repository.dart';
import 'package:bungkus_lagi/screens/main_shell_screen.dart';
import 'package:bungkus_lagi/services/food_db.dart';
import 'package:bungkus_lagi/services/gemini_service.dart';
import 'package:bungkus_lagi/services/location_service.dart';
import 'package:bungkus_lagi/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    debugPrint('Firebase belum dikonfigurasi (mode lokal SQLite): $error');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final FoodRepository? repository;
  final LocationService? locationService;
  final GeminiService? geminiService;
  final bool autoFetchLocation;

  const MyApp({
    super.key,
    this.repository,
    this.locationService,
    this.geminiService,
    this.autoFetchLocation = true,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedRepository = repository ??
        AppFoodRepository(
          firestoreService: FirestoreService(),
          foodDb: FoodDb(),
        );
    final resolvedLocation = locationService ?? LocationService();
    final resolvedGemini = geminiService ?? GeminiService();

    return MultiBlocProvider(
      providers: [
        BlocProvider<FoodBloc>(
          create: (_) =>
              FoodBloc(repository: resolvedRepository)..add(const LoadFoods()),
        ),
        BlocProvider<LocationBloc>(
          create: (_) {
            final bloc = LocationBloc(locationService: resolvedLocation);
            if (autoFetchLocation) {
              bloc.add(const FetchCurrentLocation());
            }
            return bloc;
          },
        ),
        BlocProvider<AiBloc>(
          create: (_) => AiBloc(geminiService: resolvedGemini),
        ),
      ],
      child: MaterialApp(
        title: 'BungkusLagi',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const MainShellScreen(),
      ),
    );
  }
}
