import 'package:domain/entities/home/cat_state.dart';
import 'package:domain/repositories/home/cat_state_repository.dart';
import '../dto/cat_state_dto.dart';
import '../storage/json_file_saver.dart';

class FileCatStateRepository implements CatStateRepository {
  final JsonFileSaver _store;
  FileCatStateRepository(this._store);

  @override
  Future<CatState?> load() async {
    final json = await _store.read();
    if (json == null) return null;
    try {
      return CatStateDto.fromJson(json).toDomain();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(CatState state) =>
      _store.write(CatStateDto.fromDomain(state).toJson());
}