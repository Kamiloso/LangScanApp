import 'dart:async';

import 'package:application/use_cases/ocr/extract_text_from_image.dart';
import 'package:domain/entities/ocr/ocr_cancellation.dart';
import 'package:domain/entities/ocr/ocr_image_result.dart';
import 'package:domain/repositories/ocr/text_recognizer.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:presentation/utils/file/image_files.dart';
import 'package:presentation/viewmodels/main_container/navigation_viewmodel.dart';

enum OcrStatus { selecting, processing, finished }

/// The OCR page that lies over the current page: picking images,
/// running the extraction one image at a time and holding the results.
class OcrViewModel extends ChangeNotifier {
  OcrViewModel({
    required TextRecognizer recognizer,
    required ExtractTextFromImage extractText,
    required NavigationViewModel navigation,
  })  : _recognizer = recognizer,
        _extractText = extractText,
        _navigation = navigation,
        _menuExpanded = navigation.isMenuExpanded {
    _navigation.addListener(_onNavigation);
  }

  final TextRecognizer _recognizer;
  final ExtractTextFromImage _extractText;
  final NavigationViewModel _navigation;
  OcrCancellation? _cancellation;
  bool _menuExpanded;

  bool _isOpen = false;
  bool get isOpen => _isOpen;

  OcrStatus _status = OcrStatus.selecting;
  OcrStatus get status => _status;

  bool _loadingModels = false;
  bool get isLoadingModels => _loadingModels;

  String? _modelError;
  String? get modelError => _modelError;

  int _total = 0;
  int get totalCount => _total;

  int _done = 0;
  int get doneCount => _done;

  String? _currentName;
  String? get currentName => _currentName;

  final List<OcrImageResult> _results = [];
  List<OcrImageResult> get results => List.unmodifiable(_results);

  /// null = indeterminate (models are loading).
  double? get progress =>
      (_loadingModels || _total == 0) ? null : _done / _total;

  /// All extracted text, images separated by an empty line.
  /// TODO: this is what the flashcard generation will take.
  String get combinedText => _results
      .where((r) => r.text.isNotEmpty)
      .map((r) => r.text)
      .join('\n\n');

  // ---------------------------------------------------------------- page

  /// NavigationViewModel notifies both when the menu is expanded/collapsed
  /// (isMenuExpanded changes) and when a page button is clicked (it does
  /// not). Only a click on a page button leaves the OCR page.
  void _onNavigation() {
    final expanded = _navigation.isMenuExpanded;
    if (expanded != _menuExpanded) {
      _menuExpanded = expanded;
      return;
    }
    close();
  }

  void openOcrPage() {
    if (_isOpen) return;
    _isOpen = true;
    _resetSession();
    notifyListeners();
    unawaited(_ensureModels()); // warm up while the user picks images
  }

  /// Leaves the page; a running extraction is cancelled.
  void close() {
    if (!_isOpen) return;
    _isOpen = false;
    _resetSession();
    notifyListeners();
  }

  void _resetSession() {
    _cancellation?.cancel();
    _cancellation = null;
    _status = OcrStatus.selecting;
    _results.clear();
    _total = 0;
    _done = 0;
    _currentName = null;
    _modelError = null;
  }

  // ---------------------------------------------------------- extraction

  Future<void> pickAndProcess() async =>
      processFiles(await ImageFiles.pick());

  /// Also called by drag & drop, which opens the page when it is closed.
  Future<void> processFiles(List<String> paths) async {
    if (paths.isEmpty || _status == OcrStatus.processing) return;

    _isOpen = true;
    _resetSession();
    final cancellation = _cancellation = OcrCancellation();
    _status = OcrStatus.processing;
    _total = paths.length;
    notifyListeners();

    if (!await _ensureModels()) {
      if (!cancellation.isCancelled) {
        _status = OcrStatus.selecting; // the error is shown on the picker
        notifyListeners();
      }
      return;
    }

    try {
      for (final path in paths) {
        if (cancellation.isCancelled) return;
        _currentName = p.basename(path);
        notifyListeners();

        _results.add(await _extractText(path, cancellation: cancellation));
        _done++;
        notifyListeners();
      }
    } on OcrCancelledException {
      return; // the page was closed, state is already reset
    }

    _status = OcrStatus.finished;
    notifyListeners();
  }

  Future<bool> _ensureModels() async {
    if (_recognizer.isReady) return true;
    _loadingModels = true;
    _modelError = null;
    notifyListeners();
    try {
      await _recognizer.initialize();
      return true;
    } catch (e) {
      _modelError = '$e';
      return false;
    } finally {
      _loadingModels = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _navigation.removeListener(_onNavigation);
    _cancellation?.cancel();
    super.dispose();
  }
}