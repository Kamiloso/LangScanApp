import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/responsive%20ui/window_size_manager.dart';
import 'package:provider/provider.dart';
import 'app/app.dart';
import 'app/app_dependencies.dart';

Future<void> main() async {
  //before the render starts
  WidgetsFlutterBinding.ensureInitialized();
  WindowSizeManager.setMinimumSize();

  final dependencies = await AppDependencies.create();

  runApp(
    MultiProvider(
      providers: dependencies.providers,
      child: const MyApp(),
    ),
  );
}