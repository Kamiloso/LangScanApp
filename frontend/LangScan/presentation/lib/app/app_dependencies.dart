import 'dart:io';
import 'package:domain/repositories/home/cat_state_repository.dart';
import 'package:domain/repositories/home/shop_inventory_repository.dart';
import 'package:infrastructure/repositories/file_cat_state_repository.dart';
import 'package:infrastructure/repositories/file_shop_inventory_repository.dart';
import 'package:infrastructure/storage/json_file_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:presentation/viewmodels/account/account_viewmodel.dart';
import 'package:presentation/viewmodels/activities/activities_viewmodel.dart';
import 'package:presentation/viewmodels/flashcards/flashcards_viewmodel.dart';
import 'package:presentation/viewmodels/home/cat_bar_viewmodel.dart';
import 'package:presentation/viewmodels/home/cat_hand_viewmodel.dart';
import 'package:presentation/viewmodels/home/cat_shop_viewmodel.dart';
import 'package:presentation/viewmodels/main_container/navigation_viewmodel.dart';
import 'package:presentation/viewmodels/main_container/theme_viewmodel.dart';
import 'package:presentation/viewmodels/ocr_viewmodel.dart';
import 'package:presentation/viewmodels/repetition/repetition_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// Composition root: creates the repositories (loading their data from
/// disk) and exposes all providers. The only place that knows both the
/// infrastructure and the presentation layer.
class AppDependencies {
  AppDependencies._({required this.catRepository, required this.shopRepository});

  final CatStateRepository catRepository;
  final ShopInventoryRepository shopRepository;

  static Future<AppDependencies> create() async {
    final dir = await getApplicationSupportDirectory();

    return AppDependencies._(
      catRepository: await FileCatStateRepository.open(
        JsonFileSaver(File('${dir.path}/cat_state.json')),
      ),
      shopRepository: await FileShopInventoryRepository.open(
        JsonFileSaver(File('${dir.path}/shop_inventory.json')),
      ),
    );
  }

  List<SingleChildWidget> get providers => [
        ChangeNotifierProvider(create: (_) => NavigationViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
        ChangeNotifierProvider(create: (_) => OcrViewModel()),
        ChangeNotifierProvider(create: (_) => RepetitionViewModel()),
        ChangeNotifierProvider(create: (_) => FlashcardsViewModel()),
        ChangeNotifierProvider(create: (_) => ActivitiesViewModel()),
        ChangeNotifierProvider(create: (_) => AccountViewModel()),
        ChangeNotifierProvider(create: (_) => CatHandViewModel()),
        ChangeNotifierProvider(create: (_) => CatBarViewModel(catRepository)),
        ChangeNotifierProvider(create: (_) => CatShopViewModel(shopRepository)),
      ];
}