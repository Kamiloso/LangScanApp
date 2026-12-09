import 'package:domain/entities/home/cat_state.dart';

abstract interface class CatStateRepository {
  CatState get state;
  Future<void> save(CatState state);
}