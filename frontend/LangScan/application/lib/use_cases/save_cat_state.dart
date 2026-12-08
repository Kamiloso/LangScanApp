import 'package:domain/entities/home/cat_state.dart';
import 'package:domain/repositories/home/cat_state_repository.dart';

class SaveCatState {
  final CatStateRepository _repository;
  SaveCatState(this._repository);

  Future<void> call(CatState state) => _repository.save(state);
}