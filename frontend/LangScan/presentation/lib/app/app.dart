import 'package:flutter/material.dart';
import 'package:presentation/viewmodels/home/cat_bar_viewmodel.dart';
import 'package:presentation/views/main_container.dart';
import 'package:provider/provider.dart';

//main application Widget
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  //Flutter key for navigation without BuildContext
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();

    //with this we can have access to lifecycle events
    WidgetsBinding.instance.addObserver(this);

    //delay inner code until the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _navigatorKey.currentContext;
      if (ctx != null) {
        final catVm = ctx.read<CatBarViewModel>();

        //applies the offline elapsed decay of cat's needs
        catVm.decay();

        //real-time draining of cat's needs on screen
        catVm.liveDecay();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final ctx = _navigatorKey.currentContext;
    if (ctx == null) return;

    switch (state) {
      case AppLifecycleState.resumed:
        ctx.read<CatBarViewModel>().decay();
      case AppLifecycleState.paused ||
            AppLifecycleState.hidden ||
            AppLifecycleState.detached:
        ctx.read<CatBarViewModel>().save();
      default:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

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