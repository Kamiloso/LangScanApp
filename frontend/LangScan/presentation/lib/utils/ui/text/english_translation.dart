import 'package:presentation/utils/ui/text/text_origin.dart';

class EnglishTranslation implements TextOrigin{

  //home page
  @override String get mrLucky => "Mr. Lucky";
  @override String get shopBuy => "Buy";

  //repetition page
  @override String get searchHint => "Search repetitions...";
  @override String get edit => "EDIT";
  @override String get longTerm => "Long-term";
  @override String get shortTerm => "Short-term";
  @override String get custom => "Custom";
  @override String get nextRepetition => "Next repetition";
  @override String get progress => "Progress";
  @override String get pause => "Pause";
  @override String get resume => "Resume";
  @override String get restart => "Restart";
  @override String get delete => "Delete";
  @override String get noRepetitions => "No repetition schedules";
  @override String get selectRepetition => "Select a repetition from the list";
  @override String get finished => "Finished";
  @override String get day => "Day";

  //flashcards page
  @override String get newSet => "New set";
  @override String get setName => "Set name";
  @override String get selectSet => "Select a set from the list";
  @override String get noSets => "No flashcard sets";
  @override String get noCards => "This set is empty";
  @override String get fluent => "Fluent";
  @override String get review => "Review";
  @override String get challenging => "Challenging";
  @override String get translation => "Translation";
  @override String get definition => "Definition";
  @override String get example => "Example";
  @override String get restoreOriginal => "Restore original";
  @override String get save => "Save";
  @override String get cancel => "Cancel";
  @override String get back => "Back";

  //activities page
  @override String get activitiesTitle => "Activities";
  @override String get gamesTitle => "Games";
  @override String get typeWord => "Typing";
  @override String get browseCards => "Browse cards";
  @override String get squares => "Squares";
  @override String get crossword => "Crossword";
  @override String get memory => "Memory";
  @override String get selectActivity => "Select an activity or a game";
  @override String get flashcardSets => "Flashcard sets";
  @override String get timeLimit => "Time limit";
  @override String get noLimit => "No limit";
  @override String get start => "Start";
  @override String get notEnoughCards => "Not enough flashcards, minimum";

  //account page
  @override String get nativeLanguage => "Native language";
  @override String get learningLanguages => "Languages you learn";
  @override String get addLanguage => "Add language";
  @override String get level => "Level";
  @override String get logout => "Log out";

  //ocr
  @override String get ocrTitle => "Add photos";
  @override String get ocrChooseImages => "Choose images";
  @override String get ocrDropHint => "Drag images here or click to choose from disk";
  @override String get ocrPickHint => "Tap to choose images from the gallery or files";
  @override String get ocrLoadingModels => "Loading the recognition model…";
  @override String get ocrRecognizing => "Recognizing text";
  @override String get ocrNoText => "No text found";
  @override String get ocrImageFailed => "Could not read this image";
  @override String get ocrModelError => "Could not load the OCR model";
  @override String get ocrCopy => "Copy text";
  @override String get ocrCopied => "Copied";
  @override String get ocrDone => "Done";
}