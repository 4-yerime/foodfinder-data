import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'controllers/restaurant_controller.dart';
import 'repositories/restaurant_repository.dart';
import 'screens/main_shell.dart';
import 'services/api_service.dart';
import 'services/location_service.dart';
import 'services/storage_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Wire the layers together: Service -> Repository -> Controller -> UI.
  final storage = await StorageService.create();
  final controller = RestaurantController(
    repository: RestaurantRepository(
      api: ApiService(),
      storage: storage,
      loadBundledJson: () => rootBundle.loadString('assets/restaurants.json'),
    ),
    storage: storage,
    location: LocationService(),
  )..restoreSavedState();

  runApp(FoodFinderApp(controller: controller));
  controller.load();
}

class FoodFinderApp extends StatelessWidget {
  final RestaurantController controller;
  const FoodFinderApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FoodFinder Covilhã',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: MainShell(controller: controller),
    );
  }
}
