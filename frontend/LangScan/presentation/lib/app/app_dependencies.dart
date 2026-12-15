import 'dart:io';
import 'package:application/use_cases/ocr/extract_text_from_image.dart';
import 'package:domain/repositories/home/cat_state_repository.dart';
import 'package:domain/repositories/home/shop_inventory_repository.dart';
import 'package:domain/repositories/ocr/text_recognizer.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:infrastructure/ocr/model_management/ocr_model_profile.dart';
import 'package:infrastructure/ocr/ocr_engine.dart';
import 'package:infrastructure/repositories/file_cat_state_repository.dart';
import 'package:infrastructure/repositories/file_shop_inventory_repository.dart';
import 'package:infrastructure/storage/json_file_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:presentation/adapters/ocr/flutter_onnx_session_factory.dart';
import 'package:presentation/viewmodels/account/account_viewmodel.dart';
import 'package:presentation/viewmodels/activities/activities_viewmodel.dart';
import 'package:presentation/viewmodels/flashcards/flashcards_viewmodel.dart';
import 'package:presentation/viewmodels/home/cat_bar_viewmodel.dart';
import 'package:presentation/viewmodels/home/cat_hand_viewmodel.dart';
import 'package:presentation/viewmodels/home/cat_shop_viewmodel.dart';
import 'package:presentation/viewmodels/main_container/navigation_viewmodel.dart';
import 'package:presentation/viewmodels/main_container/theme_viewmodel.dart';
import 'package:presentation/viewmodels/ocr/ocr_viewmodel.dart';
import 'package:presentation/viewmodels/repetition/repetition_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// Composition root: creates the repositories (loading their data from
/// disk) and exposes all providers. The only place that knows both the
/// infrastructure and the presentation layer.
class AppDependencies {
  AppDependencies._({
    required this.catRepository, 
    required this.shopRepository,
    required this.textRecognizer,
    required this.extractTextFromImage,
    });

  final CatStateRepository catRepository;
  final ShopInventoryRepository shopRepository;

  final TextRecognizer textRecognizer;
  final ExtractTextFromImage extractTextFromImage;

  static Future<AppDependencies> create() async {
    final dir = await getApplicationSupportDirectory();

    //models are loaded lazily, when the OCR page is opened for the first time
    final textRecognizer = OcrEngine(
      profile: OcrModelProfile.forPlatform(),
      sessions: FlutterOnnxSessionFactory(),
      loadAsset: rootBundle.load,
      getSupportDirectory: getApplicationSupportDirectory,
    );

    return AppDependencies._(
      catRepository: await FileCatStateRepository.open(
        JsonFileSaver(File('${dir.path}/cat_state.json')),
      ),
      shopRepository: await FileShopInventoryRepository.open(
        JsonFileSaver(File('${dir.path}/shop_inventory.json')),
      ),
      textRecognizer: textRecognizer,
      extractTextFromImage: ExtractTextFromImage(textRecognizer),
    );
  }

  List<SingleChildWidget> get providers => [
        ChangeNotifierProvider(create: (_) => NavigationViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
        ChangeNotifierProvider(
          create: (context) => OcrViewModel(
            recognizer: textRecognizer,
            extractText: extractTextFromImage,
            navigation: context.read<NavigationViewModel>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => RepetitionViewModel()),
        ChangeNotifierProvider(create: (_) => FlashcardsViewModel()),
        ChangeNotifierProvider(create: (_) => ActivitiesViewModel()),
        ChangeNotifierProvider(create: (_) => AccountViewModel()),
        ChangeNotifierProvider(create: (_) => CatHandViewModel()),
        ChangeNotifierProvider(create: (_) => CatBarViewModel(catRepository)),
        ChangeNotifierProvider(create: (_) => CatShopViewModel(shopRepository)),
      ];
}