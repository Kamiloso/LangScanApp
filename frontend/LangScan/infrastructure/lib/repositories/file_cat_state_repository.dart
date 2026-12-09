import 'package:domain/entities/home/cat_state.dart';
import 'package:domain/repositories/home/cat_state_repository.dart';
import '../storage/json_file_saver.dart';

// Whole state lives in memory, every save rewrites the file.
class FileCatStateRepository implements CatStateRepository {
  FileCatStateRepository._(this._saver, this._state);

  final JsonFileSaver _saver;
  CatState _state;
  Future<void> _writeQueue = Future.value();

  static Future<FileCatStateRepository> open(JsonFileSaver saver) async {
    CatState? loaded;
    try {
      final j = await saver.read();
      if (j != null) {
        loaded = CatState(
          thirst: (j['thirst'] as num).toDouble(),
          hunger: (j['hunger'] as num).toDouble(),
          boredom: (j['boredom'] as num).toDouble(),
          lastUpdated: DateTime.parse(j['lastUpdated'] as String).toLocal(),
        );
      }
    } catch (_) {
      // corrupted file: start from the initial state
    }
    return FileCatStateRepository._(
      saver,
      loaded ?? CatState.initial(DateTime.now()),
    );
  }

  @override
  CatState get state => _state;

  @override
  Future<void> save(CatState state) {
    _state = state;
    final data = {
      'thirst': state.thirst,
      'hunger': state.hunger,
      'boredom': state.boredom,
      'lastUpdated': state.lastUpdated.toUtc().toIso8601String(),
    };
    // one write at a time (the saver uses a single tmp file)
    _writeQueue = _writeQueue.catchError((_) {}).then((_) => _saver.write(data));
    return _writeQueue;
  }
}