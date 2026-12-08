import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:presentation/utils/ui/responsive%20ui/window_size_manager.dart';
import 'package:presentation/viewmodels/home/cat_bar_viewmodel.dart';
import 'package:presentation/viewmodels/home/cat_shop_viewmodel.dart';
import 'package:presentation/viewmodels/main_container/theme_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:presentation/viewmodels/home/cat_hand_viewmodel.dart';
import 'package:presentation/views/main_container.dart';
import 'package:presentation/viewmodels/main_container/navigation_viewmodel.dart';
import 'package:presentation/viewmodels/ocr_viewmodel.dart';
import 'package:application/use_cases/load_cat_state.dart';
import 'package:application/use_cases/save_cat_state.dart';
import 'package:application/use_cases/get_shop_items.dart';
import 'package:infrastructure/repositories/file_cat_state_repository.dart';
import 'package:infrastructure/repositories/static_shop_catalog_repository.dart';
import 'package:infrastructure/storage/json_file_saver.dart';
import 'package:presentation/viewmodels/repetition/repetition_viewmodel.dart';
import 'package:presentation/viewmodels/flashcards/flashcards_viewmodel.dart';
import 'package:presentation/viewmodels/activities/activities_viewmodel.dart';
import 'package:presentation/viewmodels/account/account_viewmodel.dart';


//TODO: move usecases/viewmodels elsewhere 
Future<void> main() async {

  //before the render starts
  WidgetsFlutterBinding.ensureInitialized();
  WindowSizeManager.setMinimumSize();

  //get correct path for local cache
  final dir = await getApplicationSupportDirectory();

  //cat usecase initialize so the cat needs are updated
  //correctly in the UI when its renderered
  final repository = FileCatStateRepository(
    JsonFileSaver(File('${dir.path}/cat_state.json')),
  );
  final saveCatState = SaveCatState(repository);
  final initialCatState = await LoadCatState(repository)();

  //shop usecases
  final shopCatalogRepository = StaticShopCatalogRepository();
  final getShopItems = GetShopItems(shopCatalogRepository);

  runApp(
    //singletons (dependency injection)
    MultiProvider(
      providers: [

        //states
        Provider<SaveCatState>.value(value: saveCatState),

        //viewmodels
        ChangeNotifierProvider(create: (_) => NavigationViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
        ChangeNotifierProvider(create: (_) => OcrViewModel()),
        ChangeNotifierProvider(create: (_) => RepetitionViewModel()),
        ChangeNotifierProvider(create: (_) => FlashcardsViewModel()),
        ChangeNotifierProvider(create: (_) => ActivitiesViewModel()),
        ChangeNotifierProvider(create: (_) => AccountViewModel()),
        ChangeNotifierProvider(create: (_) => CatHandViewModel()),
        ChangeNotifierProvider(create: (_) => CatBarViewModel(initial: initialCatState)),
        ChangeNotifierProvider(create: (_) => CatShopViewModel(getShopItems)..loadCatalog(),),
      ],

      //the UI
      child: const MyApp(),
    ),
  );
}


//main application Widget
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

//state object of MyApp
class _MyAppState extends State<MyApp> with WidgetsBindingObserver {

  //Flutter key for navigation without BuildContext
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  //called when this widget is added to the Flutter widget tree
  @override
  void initState() {
    super.initState();

    //with this we can have access to lifecycle events
    WidgetsBinding.instance.addObserver(this);

    //delay inner code until the current fram is finished building
    WidgetsBinding.instance.addPostFrameCallback((_) {

      final ctx = _navigatorKey.currentContext;
      if (ctx != null) {
        final catVm = ctx.read<CatBarViewModel>();

        //applies the offline elapsed decay of cat's need
        catVm.decay();

        //real-time draining of cat's needs on screen
        catVm.liveDecay();
      }
    });
  }

  //this one listens to any changes in the lifecycle
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final ctx = _navigatorKey.currentContext;
    if (ctx == null) return;

    //handles logic of cat's needs draining in case of pause
    switch (state) {
      case AppLifecycleState.resumed:
        ctx.read<CatBarViewModel>().decay();
      case AppLifecycleState.paused:
        _persistCatState(ctx);
      default:
        break;
    }
  }

  Future<void> _persistCatState(BuildContext ctx) {
    final state = ctx.read<CatBarViewModel>().toState();
    return ctx.read<SaveCatState>()(state);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  //building the actual widget
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'LangScanApp',
      debugShowCheckedModeBanner: false,
      home: const MainContainer(),
    );
  }
}