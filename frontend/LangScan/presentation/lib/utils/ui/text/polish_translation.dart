import 'package:presentation/utils/ui/text/text_origin.dart';

class PolishTranslation implements TextOrigin{

  //home page
  @override String get mrLucky => "Pan. Lucky";
  @override String get shopBuy => "Kup";

  //repetition page
  @override String get searchHint => "Szukaj powtórki...";
  @override String get edit => "EDYTUJ";
  @override String get longTerm => "Długoterminowy";
  @override String get shortTerm => "Krótkoterminowy";
  @override String get custom => "Własny";
  @override String get nextRepetition => "Następna powtórka";
  @override String get progress => "Postęp";
  @override String get pause => "Wstrzymaj";
  @override String get resume => "Wznów";
  @override String get restart => "Zrestartuj";
  @override String get delete => "Usuń";
  @override String get noRepetitions => "Brak harmonogramów powtórek";
  @override String get selectRepetition => "Wybierz powtórkę z listy";
  @override String get finished => "Ukończono";
  @override String get day => "Dzień";

  //flashcards page
  @override String get newSet => "Nowy zestaw";
  @override String get setName => "Nazwa zestawu";
  @override String get selectSet => "Wybierz zestaw z listy";
  @override String get noSets => "Brak zestawów fiszek";
  @override String get noCards => "Ten zestaw jest pusty";
  @override String get fluent => "Opanowane";
  @override String get review => "Do powtórki";
  @override String get challenging => "Trudne";
  @override String get translation => "Tłumaczenie";
  @override String get definition => "Definicja";
  @override String get example => "Przykład";
  @override String get restoreOriginal => "Przywróć oryginał";
  @override String get save => "Zapisz";
  @override String get cancel => "Anuluj";
  @override String get back => "Wróć";

  //activities page
  @override String get activitiesTitle => "Aktywności";
  @override String get gamesTitle => "Gry";
  @override String get typeWord => "Wpisywanie";
  @override String get browseCards => "Przeglądanie";
  @override String get squares => "Squares";
  @override String get crossword => "Krzyżówka";
  @override String get memory => "Memory";
  @override String get selectActivity => "Wybierz aktywność lub grę";
  @override String get flashcardSets => "Zestawy fiszek";
  @override String get timeLimit => "Limit czasu";
  @override String get noLimit => "Bez limitu";
  @override String get start => "Start";
  @override String get notEnoughCards => "Za mało fiszek, minimum";

  //account page
  @override String get nativeLanguage => "Język ojczysty";
  @override String get learningLanguages => "Języki do nauki";
  @override String get addLanguage => "Dodaj język";
  @override String get level => "Poziom";
  @override String get logout => "Wyloguj";

  //ocr
  @override String get ocrTitle => "Dodaj zdjęcia";
  @override String get ocrChooseImages => "Wybierz zdjęcia";
  @override String get ocrDropHint => "Przeciągnij zdjęcia tutaj lub kliknij, aby wybrać z dysku";
  @override String get ocrPickHint => "Kliknij, aby wybrać zdjęcia z galerii lub plików";
  @override String get ocrLoadingModels => "Ładowanie modelu rozpoznawania…";
  @override String get ocrRecognizing => "Rozpoznawanie tekstu";
  @override String get ocrNoText => "Nie znaleziono tekstu";
  @override String get ocrImageFailed => "Nie udało się odczytać tego zdjęcia";
  @override String get ocrModelError => "Nie udało się załadować modelu OCR";
  @override String get ocrCopy => "Kopiuj tekst";
  @override String get ocrCopied => "Skopiowano";
  @override String get ocrDone => "Gotowe";
}