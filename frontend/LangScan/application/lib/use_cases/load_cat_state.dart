import 'package:domain/entities/home/cat_state.dart';
import 'package:domain/repositories/home/cat_state_repository.dart';

class LoadCatState {
  final CatStateRepository _repository;
  LoadCatState(this._repository);

  Future<CatState> call() async =>
      await _repository.load() ?? CatState.initial(DateTime.now());
}