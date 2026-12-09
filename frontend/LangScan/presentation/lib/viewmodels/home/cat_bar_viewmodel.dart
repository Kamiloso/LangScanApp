import 'dart:async';
import 'package:domain/entities/home/cat_state.dart';
import 'package:domain/repositories/home/cat_state_repository.dart';
import 'package:flutter/material.dart';

enum CatNeeds { thirst, hunger, boredom }

class CatBarViewModel extends ChangeNotifier {
  CatBarViewModel(this._repository)
      : _thirst = _repository.state.thirst,
        _hunger = _repository.state.hunger,
        _boredom = _repository.state.boredom,
        _lastUpdated = _repository.state.lastUpdated;

  final CatStateRepository _repository;
  
  //export cat state
  CatState toState() => CatState(
        thirst: _thirst,
        hunger: _hunger,
        boredom: _boredom,
        lastUpdated: _lastUpdated,
      );

  Future<void> save() => _repository.save(toState());

  DateTime _lastUpdated;
  Timer? _liveTimer;
  Timer? _saveTimer;

  final double max = 100;
  final double min = 0;

  double _thirst;
  double get thirst => _thirst;

  double _hunger;
  double get hunger => _hunger;

  double _boredom;
  double get boredom => _boredom;

  //hours for a need to drain from 100 to 0 when the cat is not cared for
  static const double _hoursToEmptyHunger = 48;
  static const double _hoursToEmptyThirst = 72;
  static const double _hoursToEmptyBoredom = 96;

  //flag if cat is dead
  bool get isDead => thirst <= min && hunger <= min && boredom <= min;

  double _drainPerSecond(double hoursToEmpty) => 100 / (hoursToEmpty * 3600);

  //items, petting (positive = replenishes, negative = drains)
  void adjustNeed(CatNeeds type, double change) {
    final current = switch (type) {
      CatNeeds.thirst => _thirst,
      CatNeeds.hunger => _hunger,
      CatNeeds.boredom => _boredom,
    };
    _setNeed(type, current + change);
    _scheduleSave();
  }

  void _setNeed(CatNeeds type, double newValue) {
    final clamped = newValue.clamp(min, max);
    switch (type) {
      case CatNeeds.thirst:
        _thirst = clamped;
      case CatNeeds.hunger:
        _hunger = clamped;
      case CatNeeds.boredom:
        _boredom = clamped;
    }
    notifyListeners();
  }

  //time drains the needs (also covers time spent offline)
  void decay() {
    final now = DateTime.now();
    final seconds = now.difference(_lastUpdated).inMilliseconds / 1000;
    if (seconds <= 0) return;

    _thirst = (_thirst - seconds * _drainPerSecond(_hoursToEmptyThirst)).clamp(min, max);
    _hunger = (_hunger - seconds * _drainPerSecond(_hoursToEmptyHunger)).clamp(min, max);
    _boredom = (_boredom - seconds * _drainPerSecond(_hoursToEmptyBoredom)).clamp(min, max);
    _lastUpdated = now;
    notifyListeners();
  }

  void liveDecay({void Function()? onTick}) {
    _liveTimer?.cancel();
    _liveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      decay();
      onTick?.call();
    });
  }

  // one write after a burst of changes (e.g. 3 needs changed by one item)
  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), save);
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    _saveTimer?.cancel();
    super.dispose();
  }
}