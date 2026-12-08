import 'dart:async';
import 'package:domain/entities/home/cat_state.dart';
import 'package:flutter/material.dart';

enum CatNeeds{
  thirst,
  hunger,
  boredom
}

class CatBarViewModel extends ChangeNotifier{

  CatBarViewModel({required CatState initial})
      : _thirst = initial.thirst,
        _hunger = initial.hunger,
        _boredom = initial.boredom,
        _lastUpdated = initial.lastUpdated;
  
  CatState toState() => CatState(
        thirst: _thirst,
        hunger: _hunger,
        boredom: _boredom,
        lastUpdated: _lastUpdated,
      );

  DateTime _lastUpdated;
  Timer? _liveTimer;

  final double max = 100;
  final double min = 0;

  double _thirst;
  double get thirst => _thirst;

  double _hunger;
  double get hunger => _hunger;

  double _boredom;
  double get boredom => _boredom;

  static const double _hoursToEmptyHunger = 48;
  static const double _hoursToEmptyThirst = 72;
  static const double _hoursToEmptyBoredom = 96;

  double _drainPerSecond(double hoursToEmpty) => 100 / (hoursToEmpty * 3600);

  void adjustNeed(CatNeeds type, double change) {
    final current = switch (type) {
      CatNeeds.thirst => _thirst,
      CatNeeds.hunger => _hunger,
      CatNeeds.boredom => _boredom,
    };
    _setNeed(type, current + change);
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

  @override
  void dispose() {
    _liveTimer?.cancel();
    super.dispose();
  }
}