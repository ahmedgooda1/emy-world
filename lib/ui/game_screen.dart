import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/palette.dart';
import '../core/strings.dart';
import '../data/places.dart';
import '../data/route.dart';
import '../domain/game_state.dart';
import '../game/scene.dart';
import '../game/world_game.dart';
import '../state/game_controller.dart';
import '../state/providers.dart';
import 'hud/hud.dart';
import 'hud/joystick.dart';
import 'overlays/cards.dart';
import 'sheets/place_sheet.dart';
import 'sheets/resume_sheet.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key, this.saved});

  final GameState? saved;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> with WidgetsBindingObserver {
  final ValueNotifier<Offset> _move = ValueNotifier<Offset>(Offset.zero);
  final ValueNotifier<bool> _running = ValueNotifier<bool>(false);
  final ValueNotifier<GoalInfo?> _goal = ValueNotifier<GoalInfo?>(null);
  final ValueNotifier<String?> _near = ValueNotifier<String?>(null);
  final ValueNotifier<SceneZone?> _zone = ValueNotifier<SceneZone?>(null);
  final ValueNotifier<bool> _savedFlash = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _firstPerson = ValueNotifier<bool>(false);

  late final WorldGame _game;
  late GameState _start;
  Timer? _toastTimer;
  Timer? _flashTimer;
  String? _toast;
  bool _completionShown = false;
  String? _facadeId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start = widget.saved ?? GameState.fresh;
    final Place? inside =
        _start.interiorPlaceId == null ? null : placeById(_start.interiorPlaceId!);
    final Scene scene = inside == null ? cairoScene : interiorScene(inside);
    _game = WorldGame(
      move: _move,
      running: _running,
      firstPerson: _firstPerson,
      nextStop: () => ref.read(gameControllerProvider.notifier).nextStop,
      onGoal: (GoalInfo? goal) => _goal.value = goal,
      onNearPlace: (String? id) => _near.value = id,
      onStepInto: (String id) => unawaited(_stepIntoFacade(id)),
      onZone: (SceneZone? zone) => _zone.value = zone,
      onPosition: (double x, double z) =>
          ref.read(gameControllerProvider.notifier).rememberPosition(x, z),
      startScene: scene,
      startPosition: Offset(_start.playerX, _start.playerZ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_startRun());
    });
  }

  Future<void> _startRun() async {
    final GameController controller = ref.read(gameControllerProvider.notifier);
    controller.hydrate(_start);
    if (!mounted) return;
    if (_start.hasProgress) {
      final Place? last = _start.stopsDone > 0
          ? stopPlace((_start.stopsDone - 1).clamp(0, tourRoute.length - 1))
          : null;
      final bool? keep =
          await showResumeSheet(context, state: _start, lastStopName: last?.name);
      if (!mounted) return;
      if (keep == false) {
        controller.reset();
        await controller.saveNow();
        await _game.loadScene(cairoScene, spawn: const Offset(-58, 86));
      }
    } else if (!_start.introSeen) {
      await showIntroCard(context);
      if (!mounted) return;
      controller.finishIntro();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      unawaited(ref.read(gameControllerProvider.notifier).saveNow());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _toastTimer?.cancel();
    _flashTimer?.cancel();
    _move.dispose();
    _running.dispose();
    _goal.dispose();
    _near.dispose();
    _zone.dispose();
    _savedFlash.dispose();
    _firstPerson.dispose();
    super.dispose();
  }

  void _showToast(String text) {
    setState(() => _toast = text);
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  void _flashSaved() {
    _savedFlash.value = true;
    _flashTimer?.cancel();
    _flashTimer = Timer(const Duration(milliseconds: 1400), () {
      _savedFlash.value = false;
    });
  }

  Future<void> _openPlace(Place place) async {
    final bool visited = ref.read(gameControllerProvider).visited.contains(place.id);
    final PlaceAction? action =
        await showPlaceSheet(context, place: place, visited: visited, isStop: true);
    if (!mounted || action == null) return;
    final GameController controller = ref.read(gameControllerProvider.notifier);
    if (action == PlaceAction.enter && place.hasInterior) {
      controller.setInterior(place.id);
      await _game.loadScene(interiorScene(place), spawn: const Offset(0, 62));
      _flashSaved();
    } else if (action == PlaceAction.complete) {
      if (controller.completeStop(place.id)) {
        _showToast(S.visited(place.name));
        _flashSaved();
      }
    }
  }

  /// Walked up to a building: drop to street level and show its facade.
  Future<void> _stepIntoFacade(String placeId) async {
    if (_game.scene.id.startsWith('facade:') ||
        _game.scene.id.startsWith('interior:')) {
      return;
    }
    final Place? place = placeById(placeId);
    if (place == null || !place.hasFacade) return;
    _facadeId = place.id;
    await _game.loadScene(facadeScene(place), spawn: const Offset(0, 78));
  }

  Future<void> _leaveFacade() async {
    final Place? place = _facadeId == null ? null : placeById(_facadeId!);
    _facadeId = null;
    final Offset spawn = place == null
        ? const Offset(-58, 86)
        : Offset(place.x, place.z + place.radius + 4);
    await _game.loadScene(cairoScene, spawn: spawn);
  }

  /// Jump straight to a place from the menu, landing in the same state walking
  /// there would: its facade if it has one, otherwise the map at its entrance.
  Future<void> _goToPlace(Place place) async {
    final GameController controller = ref.read(gameControllerProvider.notifier);
    controller.setInterior(null);
    if (place.hasFacade) {
      _facadeId = place.id;
      await _game.loadScene(facadeScene(place), spawn: const Offset(0, 78));
    } else {
      _facadeId = null;
      await _game.loadScene(
        cairoScene,
        spawn: Offset(place.x, place.z + place.radius + 4),
      );
    }
    _flashSaved();
  }

  Future<void> _openPlacesMenu() async {
    final Place? picked = await showModalBottomSheet<Place>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) => const _PlacesSheet(),
    );
    if (!mounted || picked == null) return;
    await _goToPlace(picked);
  }

  void _toggleCamera() {
    _firstPerson.value = !_firstPerson.value;
  }

  Future<void> _useZone(SceneZone zone) async {
    if (_game.scene.id.startsWith('facade:')) {
      if (zone.isDoor) {
        await _leaveFacade();
        return;
      }
      final Place? place = _facadeId == null ? null : placeById(_facadeId!);
      if (place != null && place.hasInterior) {
        ref.read(gameControllerProvider.notifier).setInterior(place.id);
        await _game.loadScene(interiorScene(place), spawn: const Offset(0, 62));
        _flashSaved();
      }
      return;
    }
    if (zone.isDoor) {
      await _exitInterior();
      return;
    }
    final GameState current = ref.read(gameControllerProvider);
    final Place? place =
        current.interiorPlaceId == null ? null : placeById(current.interiorPlaceId!);
    if (place != null) {
      if (ref.read(gameControllerProvider.notifier).completeStop(place.id)) {
        _showToast(S.visited(place.name));
      }
    }
    await _exitInterior();
  }

  Future<void> _exitInterior() async {
    final GameState current = ref.read(gameControllerProvider);
    final Place? place =
        current.interiorPlaceId == null ? null : placeById(current.interiorPlaceId!);
    ref.read(gameControllerProvider.notifier).setInterior(null);
    if (place != null && place.hasFacade) {
      _facadeId = place.id;
      await _game.loadScene(facadeScene(place), spawn: const Offset(0, 78));
      _flashSaved();
      return;
    }
    final Offset spawn = place == null
        ? const Offset(-58, 86)
        : Offset(place.x, place.z + place.radius + 4);
    await _game.loadScene(cairoScene, spawn: spawn);
    _flashSaved();
  }

  @override
  Widget build(BuildContext context) {
    final GameState state = ref.watch(gameControllerProvider);
    if (state.stopsDone >= sliceStopCount && !_completionShown) {
      _completionShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(showCompletionCard(context));
      });
    }

    return Scaffold(
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanUpdate: (DragUpdateDetails d) => _game.panBy(d.delta),
              child: GameWidget(game: _game),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Flexible(
                      child: ValueListenableBuilder<GoalInfo?>(
                        valueListenable: _goal,
                        builder: (BuildContext context, GoalInfo? goal, _) =>
                            GoalChip(goal: goal, stopsDone: state.stopsDone),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Counters(
                      coins: state.coins,
                      love: state.love,
                      tier: state.affectionTier,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 74),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _savedFlash,
                    builder: (BuildContext context, bool flash, _) =>
                        SaveChip(justSaved: flash),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 26,
            child: SafeArea(
              top: false,
              child: Joystick(onChanged: (Offset value) => _move.value = value),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 30,
            child: SafeArea(
              top: false,
              child: ValueListenableBuilder<bool>(
                valueListenable: _running,
                builder: (BuildContext context, bool active, _) => HoldButton(
                  icon: Icons.directions_run_rounded,
                  label: S.run,
                  active: active,
                  onHold: (bool held) => _running.value = held,
                ),
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 104,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ValueListenableBuilder<bool>(
                    valueListenable: _firstPerson,
                    builder: (BuildContext context, bool fp, _) => _HudPill(
                      label: fp ? S.cameraFirst : S.cameraBehind,
                      tooltip: fp ? S.cameraFirst : S.cameraBehind,
                      onTap: _toggleCamera,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _HudPill(
                    label: S.placesTitle,
                    tooltip: S.placesTitle,
                    onTap: () => unawaited(_openPlacesMenu()),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 112),
                child: Center(child: _buildActionPill()),
              ),
            ),
          ),
          if (_toast != null)
            Positioned(
              left: 24,
              right: 24,
              top: 128,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                    decoration: BoxDecoration(
                      color: const Color(0xF2FFF6E2),
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 8)),
                      ],
                    ),
                    child: Text(
                      _toast!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: EmyColors.inkSoft,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionPill() {
    return ValueListenableBuilder<SceneZone?>(
      valueListenable: _zone,
      builder: (BuildContext context, SceneZone? zone, _) {
        if (zone != null) {
          return PlacePill(
            label: zone.label,
            onTap: () => unawaited(_useZone(zone)),
          );
        }
        return ValueListenableBuilder<String?>(
          valueListenable: _near,
          builder: (BuildContext context, String? id, _) {
            if (id == null) return const SizedBox.shrink();
            final Place? place = placeById(id);
            if (place == null) return const SizedBox.shrink();
            return PlacePill(
              label: place.name,
              onTap: () => unawaited(_openPlace(place)),
            );
          },
        );
      },
    );
  }
}

class _HudPill extends StatelessWidget {
  const _HudPill({
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  final String label;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xF2FFF6E2),
              borderRadius: BorderRadius.circular(999),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x381E180E),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: EmyColors.inkSoft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlacesSheet extends StatelessWidget {
  const _PlacesSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: BoxDecoration(
        color: EmyColors.cream,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x401E180E), blurRadius: 30, offset: Offset(0, 12)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 46,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0x331E180E),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            S.placesTitle,
            style: const TextStyle(
              color: EmyColors.inkSoft,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            S.placesHint,
            style: const TextStyle(color: Color(0x991E180E), fontSize: 13),
          ),
          const SizedBox(height: 10),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: places.length,
              separatorBuilder: (BuildContext context, int i) => const Divider(
                height: 1,
                color: Color(0x141E180E),
              ),
              itemBuilder: (BuildContext context, int i) {
                final Place place = places[i];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    place.name,
                    style: const TextStyle(
                      color: EmyColors.inkSoft,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    place.blurb,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0x991E180E), fontSize: 12),
                  ),
                  trailing: Icon(
                    place.hasFacade
                        ? Icons.storefront_rounded
                        : Icons.place_rounded,
                    color: EmyColors.roseDeep,
                    size: 20,
                  ),
                  onTap: () => Navigator.of(context).pop(place),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
