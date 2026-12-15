import 'package:presentation/utils/ui/text/english_translation.dart';
import 'package:presentation/utils/ui/text/text_origin.dart';

//To add any new UI text you first have to add it in TextOrigin class,
//then add translations in PolishTranslation() and EnglishTranslation()
//this class provides the text  of the selected translation to the rest of the app
//may be a bit boilerplate code but I don't know how else to solve this

class AppText{
  static TextOrigin _currentLanguage = EnglishTranslation();

  static void syncLanguage(TextOrigin language)
  {
    _currentLanguage = language;
  }

  //home page
  static String get mrLucky => _currentLanguage.mrLucky;
  static String get shopBuy => _currentLanguage.shopBuy;

  //repetitions page
  static String get searchHint => _currentLanguage.searchHint;
  static String get edit => _currentLanguage.edit;
  static String get longTerm => _currentLanguage.longTerm;
  static String get shortTerm => _currentLanguage.shortTerm;
  static String get custom => _currentLanguage.custom;
  static String get nextRepetition => _currentLanguage.nextRepetition;
  static String get progress => _currentLanguage.progress;
  static String get pause => _currentLanguage.pause;
  static String get resume => _currentLanguage.resume;
  static String get restart => _currentLanguage.restart;
  static String get delete => _currentLanguage.delete;
  static String get noRepetitions => _currentLanguage.noRepetitions;
  static String get selectRepetition => _currentLanguage.selectRepetition;
  static String get finished => _currentLanguage.finished;
  static String get day => _currentLanguage.day;

  //flashcards page
  static String get newSet => _currentLanguage.newSet;
  static String get setName => _currentLanguage.setName;
  static String get selectSet => _currentLanguage.selectSet;
  static String get noSets => _currentLanguage.noSets;
  static String get noCards => _currentLanguage.noCards;
  static String get fluent => _currentLanguage.fluent;
  static String get review => _currentLanguage.review;
  static String get challenging => _currentLanguage.challenging;
  static String get translation => _currentLanguage.translation;
  static String get definition => _currentLanguage.definition;
  static String get example => _currentLanguage.example;
  static String get restoreOriginal => _currentLanguage.restoreOriginal;
  static String get save => _currentLanguage.save;
  static String get cancel => _currentLanguage.cancel;
  static String get back => _currentLanguage.back;

  //activities page
  static String get activitiesTitle => _currentLanguage.activitiesTitle;
  static String get gamesTitle => _currentLanguage.gamesTitle;
  static String get typeWord => _currentLanguage.typeWord;
  static String get browseCards => _currentLanguage.browseCards;
  static String get squares => _currentLanguage.squares;
  static String get crossword => _currentLanguage.crossword;
  static String get memory => _currentLanguage.memory;
  static String get selectActivity => _currentLanguage.selectActivity;
  static String get flashcardSets => _currentLanguage.flashcardSets;
  static String get timeLimit => _currentLanguage.timeLimit;
  static String get noLimit => _currentLanguage.noLimit;
  static String get start => _currentLanguage.start;
  static String get notEnoughCards => _currentLanguage.notEnoughCards;

  //account page
  static String get nativeLanguage => _currentLanguage.nativeLanguage;
  static String get learningLanguages => _currentLanguage.learningLanguages;
  static String get addLanguage => _currentLanguage.addLanguage;
  static String get level => _currentLanguage.level;
  static String get logout => _currentLanguage.logout;

  //ocr
  static String get ocrTitle => _currentLanguage.ocrTitle;
  static String get ocrChooseImages => _currentLanguage.ocrChooseImages;
  static String get ocrDropHint => _currentLanguage.ocrDropHint;
  static String get ocrPickHint => _currentLanguage.ocrPickHint;
  static String get ocrLoadingModels => _currentLanguage.ocrLoadingModels;
  static String get ocrRecognizing => _currentLanguage.ocrRecognizing;
  static String get ocrNoText => _currentLanguage.ocrNoText;
  static String get ocrImageFailed => _currentLanguage.ocrImageFailed;
  static String get ocrModelError => _currentLanguage.ocrModelError;
  static String get ocrCopy => _currentLanguage.ocrCopy;
  static String get ocrCopied => _currentLanguage.ocrCopied;
  static String get ocrDone => _currentLanguage.ocrDone;
}