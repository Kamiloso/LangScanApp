class OcrCancellation {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;

  void throwIfCancelled(String message) {
    if (_cancelled) throw OcrCancelledException(message: message);
  }
}

class OcrCancelledException implements Exception {
  final String message;
  const OcrCancelledException({required this.message});

  @override
  String toString() => message;
}