import 'dart:async';
import 'dart:math';

import 'package:domain/entities/home/shop_item.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:presentation/viewmodels/home/cat_hand_viewmodel.dart';
import 'package:provider/provider.dart';

/// Zakres klatek z markerów w cat.json (30 fps, 900 klatek).
class _Clip {
  final double from;
  final double to;
  const _Clip(this.from, this.to);
}

enum _Pose { rest, right, left, up, down, mouth, purr }

class CatView extends StatefulWidget {
  /// Wywoływane po upuszczeniu jedzenia/picia na kota.
  final void Function(ShopItem item) onFeed;

  /// Wywoływane co ~2 s podczas głaskania.
  final VoidCallback onPet;

  const CatView({super.key, required this.onFeed, required this.onPet});

  @override
  State<CatView> createState() => _CatViewState();
}

class _CatViewState extends State<CatView>
    with SingleTickerProviderStateMixin {
  static const String _asset = 'assets/cat/cat.json';
  static const double _fps = 30;
  static const double _totalFrames = 900;
  static const double _restFrame = 111; // marker "idle"

  // idle (losowane, kot przez większość czasu stoi)
  static const List<_Clip> _idleClips = [
    _Clip(0, 23), // blink
    _Clip(207, 284), // yawn
    _Clip(41, 112), // rozglądanie w prawo
    _Clip(283, 327), // rozglądanie w lewo
  ];

  // spojrzenie: wejście / wyjście
  static const _gazeIn = {
    _Pose.right: _Clip(41, 56),
    _Pose.down: _Clip(128, 163),
    _Pose.left: _Clip(283, 304),
    _Pose.up: _Clip(359, 394),
  };
  static const _gazeOut = {
    _Pose.right: _Clip(93, 112),
    _Pose.down: _Clip(178, 193),
    _Pose.left: _Clip(313, 327),
    _Pose.up: _Clip(393, 408),
  };

  // głaskanie
  static const _toPurr = _Clip(441, 459);
  static const _purrLoop = _Clip(459, 538);
  static const _fromPurr = _Clip(537, 565);

  // jedzenie
  static const _openMouth = _Clip(687, 732);
  static const _closeMouth = _Clip(735, 769);
  static const _undoOpenMouth = _Clip(732, 687); // gdy user się rozmyśli

  late final AnimationController _c = AnimationController(vsync: this);
  late final CatHandViewModel _hand;
  final GlobalKey _catKey = GlobalKey();
  final Random _rng = Random();

  Timer? _idleTimer;
  Timer? _petTimer;

  _Pose _current = _Pose.rest;
  _Pose _target = _Pose.rest;
  bool _busy = false;
  bool _loaded = false;
  bool _overCat = false; // przeciągany przedmiot nad kotem
  bool _petting = false;
  bool _fed = false; // przedmiot został upuszczony na kota

  double _p(double frame) => frame / _totalFrames;

  @override
  void initState() {
    super.initState();
    _hand = context.read<CatHandViewModel>();
    _hand.addListener(_onHand);
  }

  @override
  void dispose() {
    _hand.removeListener(_onHand);
    _idleTimer?.cancel();
    _petTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  // ---------- cel animacji ----------

  void _onHand() {
    if (!_hand.holding) _overCat = false;
    _refresh();
  }

  _Pose _gazeFor(Offset pointer) {
    final box = _catKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return _Pose.rest;
    final center = box.localToGlobal(box.size.center(Offset.zero));
    final d = pointer - center;
    if (d.distance < box.size.shortestSide * 0.1) return _Pose.rest;
    if (d.dx.abs() > d.dy.abs()) return d.dx > 0 ? _Pose.right : _Pose.left;
    return d.dy > 0 ? _Pose.down : _Pose.up;
  }

  _Pose _computeTarget() {
    if (_hand.holding) {
      if (_overCat) return _Pose.mouth;
      final p = _hand.pointer;
      return p == null ? _Pose.rest : _gazeFor(p);
    }
    return _petting ? _Pose.purr : _Pose.rest;
  }

  void _refresh() {
    final t = _computeTarget();
    if (t == _target) return;
    _target = t;
    _advance();
  }

  // ---------- odtwarzanie ----------

  Future<void> _play(_Clip clip) async {
    _c.value = _p(clip.from);
    final ms = ((clip.to - clip.from).abs() / _fps * 1000).round();
    await _c.animateTo(
      _p(clip.to),
      duration: Duration(milliseconds: ms),
      curve: Curves.linear,
    );
  }

  Future<void> _enter(_Pose pose) async {
    switch (pose) {
      case _Pose.right || _Pose.left || _Pose.up || _Pose.down:
        await _play(_gazeIn[pose]!); // zostaje na ostatniej klatce
      case _Pose.mouth:
        await _play(_openMouth);
      case _Pose.purr:
        await _play(_toPurr);
      case _Pose.rest:
        break;
    }
  }

  void _onEntered(_Pose pose) {
    if (pose != _Pose.purr) return;
    _c.repeat(
      min: _p(_purrLoop.from),
      max: _p(_purrLoop.to),
      period: Duration(
        milliseconds: ((_purrLoop.to - _purrLoop.from) / _fps * 1000).round(),
      ),
    );
    _petTimer?.cancel();
    _petTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => widget.onPet(),
    );
  }

  Future<void> _leave(_Pose pose) async {
    switch (pose) {
      case _Pose.right || _Pose.left || _Pose.up || _Pose.down:
        await _play(_gazeOut[pose]!);
      case _Pose.mouth:
        await _play(_fed ? _closeMouth : _undoOpenMouth);
        _fed = false;
      case _Pose.purr:
        _petTimer?.cancel();
        _c.stop();
        await _play(_fromPurr);
      case _Pose.rest:
        break;
    }
  }

  /// Przechodzi stopniowo do _target: najpierw wyjście z aktualnej pozy,
  /// potem wejście w docelową. Zmiana celu w trakcie jest uwzględniana w pętli.
  Future<void> _advance() async {
    if (_busy || !_loaded || !mounted) return;
    _busy = true;
    _idleTimer?.cancel();

    while (mounted && _current != _target) {
      if (_current != _Pose.rest) {
        await _leave(_current);
        _current = _Pose.rest;
      } else {
        final next = _target;
        await _enter(next);
        _current = next;
        _onEntered(next);
      }
    }

    _busy = false;
    if (mounted) _scheduleIdle();
  }

  // ---------- idle ----------

  void _scheduleIdle() {
    _idleTimer?.cancel();
    _idleTimer = Timer(Duration(seconds: 6 + _rng.nextInt(9)), _playIdle);
  }

  Future<void> _playIdle() async {
    if (!mounted ||
        _busy ||
        _current != _Pose.rest ||
        _target != _Pose.rest) {
      _scheduleIdle();
      return;
    }
    _busy = true;
    await _play(_idleClips[_rng.nextInt(_idleClips.length)]);
    _busy = false;
    if (!mounted) return;
    _scheduleIdle();
    _advance(); // gdyby w trakcie zmienił się cel (np. głaskanie)
  }

  // ---------- UI ----------

  void _setPetting(bool value) {
    _petting = value;
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      // dotyk: głaskanie, gdy palec jest na kocie
      onPointerDown: (e) {
        if (e.kind == PointerDeviceKind.touch) _setPetting(true);
      },
      onPointerUp: (e) {
        if (e.kind == PointerDeviceKind.touch) _setPetting(false);
      },
      onPointerCancel: (e) {
        if (e.kind == PointerDeviceKind.touch) _setPetting(false);
      },
      child: MouseRegion(
        // mysz: głaskanie, gdy kursor jest nad kotem
        onEnter: (_) => _setPetting(true),
        onExit: (_) => _setPetting(false),
        child: DragTarget<ShopItem>(
          onWillAcceptWithDetails: (_) => true,
          onMove: (_) {
            if (_overCat) return;
            _overCat = true;
            _refresh();
          },
          onLeave: (_) {
            _overCat = false;
            _refresh();
          },
          onAcceptWithDetails: (details) {
            _fed = true;
            _overCat = false;
            widget.onFeed(details.data);
            _refresh();
          },
          builder: (context, candidate, rejected) => AspectRatio(
            key: _catKey,
            aspectRatio: 1,
            child: Lottie.asset(
              _asset,
              // package: 'presentation', // jeśli asset jest w pakiecie presentation
              controller: _c,
              fit: BoxFit.contain,
              onLoaded: (composition) {
                _c.duration = composition.duration;
                _c.value = _p(_restFrame);
                _loaded = true;
                _scheduleIdle();
                _refresh();
              },
            ),
          ),
        ),
      ),
    );
  }
}