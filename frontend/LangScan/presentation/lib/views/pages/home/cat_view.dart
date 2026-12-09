import 'dart:async';
import 'dart:math';

import 'package:domain/entities/home/shop_item.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:presentation/viewmodels/home/cat_hand_viewmodel.dart';
import 'package:provider/provider.dart';

// (30 fps, 900 frames) from cat.json.
class _Clip {
  final double from;
  final double to;
  const _Clip(this.from, this.to);
}

enum _Pose { rest, dead, mouth, purr }

class CatView extends StatefulWidget {
  
  //events
  final void Function(ShopItem item) onFeed;
  final VoidCallback onPet; //the same as void Function()
  final VoidCallback onDead;

  final bool isDead;
  final String allowedDeadItemId;

  const CatView({super.key, required this.onFeed, required this.onPet, 
                  required this.onDead, required this.isDead,
                  required this.allowedDeadItemId});

  @override
  State<CatView> createState() => _CatViewState();
}

class _CatViewState extends State<CatView>
  with SingleTickerProviderStateMixin {
  static const String _asset = 'assets/cat/cat.json';
  static const double _fps = 30;
  static const double _totalFrames = 900;
  static const double _restFrame = 111; // idle pose (freeze frame)

  // idle animations (frame ranges - the animation is one timeline)
  static const List<_Clip> _idleClips = [
    _Clip(0, 23), // blink
    _Clip(207, 284), // yawn
    _Clip(41, 112), // look right
    _Clip(283, 327), // look left
    _Clip(359, 408), // look up
    _Clip(128, 178), // look down
  ];

  // petting
  static const _toPurr = _Clip(441, 459);
  static const _purrLoop = _Clip(459, 538);
  static const _fromPurr = _Clip(537, 565);

  // eating
  static const _openMouth = _Clip(687, 732);
  static const _closeMouth = _Clip(735, 769);

  // dead
  static const _toSleep = _Clip(570, 600);
  static const _sleep = _Clip(605, 655);
  static const _fromSleep = _Clip(658, 680);

  late final AnimationController _c = AnimationController(vsync: this);
  late final CatHandViewModel _hand;
  final GlobalKey _catKey = GlobalKey();
  final Random _rng = Random();

  Timer? _idleTimer;
  Timer? _petTimer;
  Timer? _sleepTimer;

  _Pose _current = _Pose.rest;
  _Pose _target = _Pose.rest;

  bool _busy = false;
  bool _loaded = false;
  bool _overCat = false; //user holds item
  bool _petting = false; //user is touching the cat
  bool _fed = false; //cat is being fed
  bool _dead = false; //cat is dead

  double _p(double frame) => frame / _totalFrames;

  @override
  void initState() {
    super.initState();
    _dead = widget.isDead;
    _hand = context.read<CatHandViewModel>();
    _hand.addListener(_onHand);
  }

  @override
  void didUpdateWidget(covariant CatView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDead != widget.isDead) {
      _dead = widget.isDead;
      if (_dead) {
        _petting = false;
        _overCat = false;
      }
      _refresh();
    }
  }

  @override
  void dispose() {
    _hand.removeListener(_onHand);
    _idleTimer?.cancel();
    _petTimer?.cancel();
    _sleepTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  //when user stops holding an item
  void _onHand() {
    if (!_hand.holding) _overCat = false;
    _refresh();
  }

  //choses the pose
  _Pose _computeTarget() {
    final canFeedCurrentItem =
        !_dead || (_hand.heldItem == widget.allowedDeadItemId);

    if (_dead && !canFeedCurrentItem) {
      return _Pose.dead;
    }
    if (_hand.holding && canFeedCurrentItem) {
      if (_overCat) return _Pose.mouth;
      return _Pose.rest;
    }
    if (!_dead && _petting) {
      return _Pose.purr;
    }
    if (_dead) {
      return _Pose.dead;
    }
    return _Pose.rest;
  }

  void _refresh() {
    final t = _computeTarget();
    if (t == _target) return;
    _target = t;
    _advance();
  }

  Future<void> _play(_Clip clip) async {
    _c.value = _p(clip.from);
    final ms = ((clip.to - clip.from).abs() / _fps * 1000).round();
    await _c.animateTo(
      _p(clip.to),
      duration: Duration(milliseconds: ms),
      curve: Curves.linear,
    );
  }

  //play animations to enter a pose
  Future<void> _enter(_Pose pose) async {
    switch (pose) {
      case _Pose.mouth:
        await _play(_openMouth);
      case _Pose.purr:
        await _play(_toPurr);
      case _Pose.dead:
        await _play(_toSleep);
      case _Pose.rest:
        break;
    }
  }

  //play animations in purr/dead
  void _onEntered(_Pose pose) {
    if (pose == _Pose.purr){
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
    
    if (pose == _Pose.dead){
    _c.repeat(
      min: _p(_sleep.from),
      max: _p(_sleep.to),
      period: Duration(
        milliseconds: ((_sleep.to - _sleep.from) / _fps * 1000).round(),
      ),
    );
    _sleepTimer?.cancel();
    _sleepTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => widget.onDead(),
    );
    }
    return;
  }

  //play animations to leave a pose
  Future<void> _leave(_Pose pose) async {
    switch (pose) {
      case _Pose.mouth:
        await _play(_fed ? _closeMouth : _closeMouth);
        _fed = false;
      case _Pose.purr:
        _petTimer?.cancel();
        _c.stop();
        await _play(_fromPurr);
      case _Pose.dead:
        _sleepTimer?.cancel();
        _c.stop();
        await _play(_fromSleep);
      case _Pose.rest:
        break;
    }
  }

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

  void _scheduleIdle() {
    _idleTimer?.cancel();
    _idleTimer = Timer(Duration(seconds: 3 + _rng.nextInt(3)), _playIdle);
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
    _advance();
  }

  void _setPetting(bool value) {
    _petting = value;
    _refresh();
  }

  bool _canAcceptItem(ShopItem? item) =>
      item != null && (!_dead || item.id == widget.allowedDeadItemId);

  bool _canFeedItem(ShopItem? item) =>
      _canAcceptItem(item) && _current == _Pose.mouth;

  @override
  Widget build(BuildContext context) {

    return Listener(
      onPointerDown: (e) {
        if (!_dead && e.kind == PointerDeviceKind.touch) _setPetting(true);
      },
      onPointerUp: (e) {
        if (e.kind == PointerDeviceKind.touch) _setPetting(false);
      },
      onPointerCancel: (e) {
        if (e.kind == PointerDeviceKind.touch) _setPetting(false);
      },
      child: MouseRegion(
        onEnter: (_) {
          if (!_dead) _setPetting(true);
        },
        onExit: (_) => _setPetting(false),
        child: DragTarget<ShopItem>(
          onWillAcceptWithDetails: (details) =>
              _canAcceptItem(details.data),
          onMove: (details) {
            if (!_canAcceptItem(details.data) || _overCat) return;
            _overCat = true;
            _refresh();
          },
          onLeave: (_) {
            _overCat = false;
            _refresh();
          },
          onAcceptWithDetails: (details) {
            if (!_canFeedItem(details.data)) return;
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