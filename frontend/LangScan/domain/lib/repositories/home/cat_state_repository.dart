import 'package:domain/entities/home/cat_state.dart';

abstract interface class CatStateRepository {
  Future<CatState?> load();
  Future<void> save(CatState state);
}