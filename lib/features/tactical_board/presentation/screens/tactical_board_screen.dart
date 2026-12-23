import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../../core/layout/responsive_center.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/board_element.dart';
import '../../domain/models/board_tool.dart';
import '../painters/board_painter.dart';
import '../painters/court_painter.dart';
import '../widgets/board_toolbar.dart';
import '../widgets/rename_marker_dialog.dart';
import '../widgets/sequence_bar.dart';
import '../widgets/tactical_board_help_dialog.dart';

class TacticalBoardScreen extends StatefulWidget {
  const TacticalBoardScreen({super.key});

  @override
  State<TacticalBoardScreen> createState() => _TacticalBoardScreenState();
}

class _TacticalBoardScreenState extends State<TacticalBoardScreen> {
  static const _markerHitRadius = 24.0;
  static const _strokeWidth = 3.5;
  static const _markerRenameHoldDuration = Duration(milliseconds: 600);

  // Regulation court is 6.1 m × 13.4 m; scale width slightly for phone screens.
  static const _courtWidthM = 6.1;
  static const _courtLengthM = 13.4;
  static const _courtDisplayWidthScale = 1.12;
  static const _courtAspectRatio =
      (_courtWidthM * _courtDisplayWidthScale) / _courtLengthM;

  static const _markerColors = [Color(0xFF2196F3), Color(0xFFF44336)];

  static const _strokeColors = [
    Colors.white,
    Color(0xFFF44336),
    Color(0xFF2196F3),
    Color(0xFFFFEB3B),
    Color(0xFFAC51B4),
  ];

  static List<PlayerMarker> get _defaultMarkers => [
    PlayerMarker(
      id: 'marker_t1_1',
      label: '1',
      position: const Offset(0.88, 0.17),
      color: _markerColors[0],
    ),
    PlayerMarker(
      id: 'marker_t1_2',
      label: '2',
      position: const Offset(0.88, 0.33),
      color: _markerColors[0],
    ),
    PlayerMarker(
      id: 'marker_t2_1',
      label: '1',
      position: const Offset(0.88, 0.62),
      color: _markerColors[1],
    ),
    PlayerMarker(
      id: 'marker_t2_2',
      label: '2',
      position: const Offset(0.88, 0.78),
      color: _markerColors[1],
    ),
  ];

  late var _elements = <BoardElement>[..._defaultMarkers];
  final _history = <List<BoardElement>>[];
  final _redoStack = <List<BoardElement>>[];

  // ── sequence ──────────────────────────────────────────────────────────────
  bool _isSequenceMode = false;
  final _sequence = <List<BoardElement>>[];
  int? _loadedFrameIndex;
  bool _isPlaying = false;
  Timer? _playbackTimer;
  int _playbackIndex = 0;

  FreehandStroke? _currentStroke;
  Offset? _arrowStart;
  Offset? _arrowCurrent;
  String? _draggingMarkerId;
  bool _draggingShuttle = false;
  Offset? _lastDragNorm;

  var _tool = BoardTool.pencil;
  Color _color = _strokeColors.first;
  var _courtSize = Size.zero;

  List<PlayerMarker> get _markers =>
      _elements.whereType<PlayerMarker>().toList();

  ShuttleMarker? get _shuttle =>
      _elements.whereType<ShuttleMarker>().firstOrNull;

  // ── history ───────────────────────────────────────────────────────────────

  void _saveHistory() {
    _history.add(List.of(_elements));
    _redoStack.clear();
  }

  void _undo() {
    if (_currentStroke != null || _arrowStart != null) {
      setState(() {
        _currentStroke = null;
        _arrowStart = null;
        _arrowCurrent = null;
      });
      return;
    }
    if (_history.isEmpty) return;
    _redoStack.add(List.of(_elements));
    setState(() => _elements = _history.removeLast());
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    _history.add(List.of(_elements));
    setState(() => _elements = _redoStack.removeLast());
  }

  bool get _hasChangesFromDefault {
    if (_currentStroke != null || _arrowStart != null) return true;
    if (_elements.any((e) => e is! PlayerMarker)) return true;

    final defaults = {for (final m in _defaultMarkers) m.id: m};
    final markers = _elements.whereType<PlayerMarker>();
    if (markers.length != _defaultMarkers.length) return true;

    for (final marker in markers) {
      final defaultMarker = defaults[marker.id];
      if (defaultMarker == null) return true;
      if (marker.position != defaultMarker.position ||
          marker.label != defaultMarker.label) {
        return true;
      }
    }
    return false;
  }

  void _clearBoard() {
    if (!_hasChangesFromDefault) return;
    _saveHistory();
    setState(() {
      _elements = [..._defaultMarkers];
      _currentStroke = null;
      _arrowStart = null;
      _arrowCurrent = null;
    });
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }

  // ── sequence methods ──────────────────────────────────────────────────────

  void _enterSequenceMode() {
    setState(() {
      _isSequenceMode = true;
      _sequence
        ..clear()
        ..add(List.of(_elements));
      _loadedFrameIndex = 0;
    });
  }

  Future<void> _exitSequenceMode() async {
    if (_sequence.isNotEmpty) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) {
          final l10n = AppLocalizations.of(ctx)!;
          return AlertDialog(
            title: Text(l10n.sequenceMode),
            content: Text(l10n.sequenceExitConfirm),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.exitLabel),
              ),
            ],
          );
        },
      );
      if (confirm != true || !mounted) return;
    }
    _stopPlayback();
    setState(() {
      _isSequenceMode = false;
      _sequence.clear();
      _loadedFrameIndex = null;
    });
  }

  void _addStep() {
    setState(() {
      _sequence.add(List.of(_elements));
      _loadedFrameIndex = _sequence.length - 1;
      _elements = _elements
          .where((e) => e is PlayerMarker || e is ShuttleMarker)
          .toList();
      _history.clear();
      _redoStack.clear();
    });
  }

  void _loadFrame(int index) {
    _stopPlayback();
    setState(() {
      _loadedFrameIndex = index;
      _elements = List.of(_sequence[index]);
      _history.clear();
      _redoStack.clear();
    });
  }

  void _startPlayback() {
    if (_sequence.isEmpty) return;
    _playbackIndex = 0;
    setState(() {
      _isPlaying = true;
      _loadedFrameIndex = 0;
      _elements = List.of(_sequence[0]);
    });
    _playbackTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      _playbackIndex++;
      if (_playbackIndex >= _sequence.length) {
        _stopPlayback();
        return;
      }
      setState(() {
        _loadedFrameIndex = _playbackIndex;
        _elements = List.of(_sequence[_playbackIndex]);
      });
    });
  }

  void _stopPlayback() {
    _playbackTimer?.cancel();
    _playbackTimer = null;
    if (_isPlaying) setState(() => _isPlaying = false);
  }

  // ── coordinate helpers ────────────────────────────────────────────────────

  Offset _normalize(Offset local) => Offset(
    (local.dx / _courtSize.width).clamp(0.0, 1.0),
    (local.dy / _courtSize.height).clamp(0.0, 1.0),
  );

  PlayerMarker? _markerAt(Offset localPos) {
    for (final marker in _markers.reversed) {
      final center = Offset(
        marker.position.dx * _courtSize.width,
        marker.position.dy * _courtSize.height,
      );
      if ((center - localPos).distance <= _markerHitRadius) return marker;
    }
    return null;
  }

  bool _shuttleHit(Offset localPos) {
    final s = _shuttle;
    if (s == null) return false;
    final center = Offset(
      s.position.dx * _courtSize.width,
      s.position.dy * _courtSize.height,
    );
    return (center - localPos).distance <= _markerHitRadius;
  }

  // ── gestures ──────────────────────────────────────────────────────────────

  void _onPanStart(DragStartDetails d) {
    final local = d.localPosition;
    final norm = _normalize(local);

    if (_shuttleHit(local)) {
      _saveHistory();
      setState(() {
        _draggingShuttle = true;
        _lastDragNorm = norm;
      });
      return;
    }

    final hit = _markerAt(local);
    if (hit != null) {
      _saveHistory();
      setState(() {
        _draggingMarkerId = hit.id;
        _lastDragNorm = norm;
      });
      return;
    }

    _draggingMarkerId = null;
    switch (_tool) {
      case BoardTool.pencil:
        setState(
          () => _currentStroke = FreehandStroke(
            points: [norm],
            color: _color,
            strokeWidth: _strokeWidth,
          ),
        );
      case BoardTool.arrow:
        setState(() {
          _arrowStart = norm;
          _arrowCurrent = norm;
        });
      case BoardTool.shuttle:
        _saveHistory();
        setState(() {
          _elements = [
            ..._elements.where((e) => e is! ShuttleMarker),
            ShuttleMarker(position: norm),
          ];
          _draggingShuttle = true;
          _lastDragNorm = norm;
        });
    }
  }

  void _onPanUpdate(DragUpdateDetails d) {
    final norm = _normalize(d.localPosition);

    if (_draggingShuttle) {
      setState(() {
        _lastDragNorm = norm;
        _elements = _elements
            .map((e) => e is ShuttleMarker ? e.copyWith(position: norm) : e)
            .toList();
      });
      return;
    }

    if (_draggingMarkerId != null) {
      final delta = norm - (_lastDragNorm ?? norm);
      setState(() {
        _lastDragNorm = norm;
        _elements = _elements.map((e) {
          if (e is PlayerMarker && e.id == _draggingMarkerId) {
            return e.copyWith(
              position: Offset(
                (e.position.dx + delta.dx).clamp(0.0, 1.0),
                (e.position.dy + delta.dy).clamp(0.0, 1.0),
              ),
            );
          }
          return e;
        }).toList();
      });
      return;
    }

    switch (_tool) {
      case BoardTool.pencil:
        if (_currentStroke == null) return;
        setState(
          () => _currentStroke = _currentStroke!.withPoints([
            ..._currentStroke!.points,
            norm,
          ]),
        );
      case BoardTool.arrow:
        if (_arrowStart != null) setState(() => _arrowCurrent = norm);
      case BoardTool.shuttle:
        break;
    }
  }

  void _onPanEnd(DragEndDetails _) {
    if (_draggingShuttle) {
      setState(() {
        _draggingShuttle = false;
        _lastDragNorm = null;
      });
      return;
    }

    if (_draggingMarkerId != null) {
      setState(() {
        _draggingMarkerId = null;
        _lastDragNorm = null;
      });
      return;
    }

    switch (_tool) {
      case BoardTool.pencil:
        final stroke = _currentStroke;
        if (stroke == null || stroke.points.length < 2) {
          setState(() => _currentStroke = null);
          return;
        }
        _saveHistory();
        setState(() {
          _elements = [..._elements, stroke];
          _currentStroke = null;
        });
      case BoardTool.arrow:
        final start = _arrowStart;
        final end = _arrowCurrent;
        if (start != null && end != null) {
          final dist =
              (Offset(
                        start.dx * _courtSize.width,
                        start.dy * _courtSize.height,
                      ) -
                      Offset(
                        end.dx * _courtSize.width,
                        end.dy * _courtSize.height,
                      ))
                  .distance;
          if (dist > 8) {
            _saveHistory();
            setState(() {
              _elements = [
                ..._elements,
                ArrowElement(
                  start: start,
                  end: end,
                  color: _color,
                  strokeWidth: _strokeWidth,
                ),
              ];
            });
          }
        }
        setState(() {
          _arrowStart = null;
          _arrowCurrent = null;
        });
      case BoardTool.shuttle:
        break;
    }
  }

  Future<void> _onLongPressStart(LongPressStartDetails d) async {
    final marker = _markerAt(d.localPosition);
    if (marker == null) return;

    final result = await showDialog<String>(
      context: context,
      builder: (_) => RenameMarkerDialog(initialLabel: marker.label),
    );
    if (!mounted || result == null || result.isEmpty) return;

    _saveHistory();
    setState(() {
      _elements = _elements.map((e) {
        if (e is PlayerMarker && e.id == marker.id) {
          return e.copyWith(label: result);
        }
        return e;
      }).toList();
    });
  }

  GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>
  _longPressFactory() {
    return GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
      () => LongPressGestureRecognizer(duration: _markerRenameHoldDuration),
      (recognizer) {
        recognizer.onLongPressStart = _onLongPressStart;
      },
    );
  }

  GestureRecognizerFactoryWithHandlers<PanGestureRecognizer> _panFactory() {
    return GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
      PanGestureRecognizer.new,
      (recognizer) {
        recognizer
          ..onStart = _onPanStart
          ..onUpdate = _onPanUpdate
          ..onEnd = _onPanEnd;
      },
    );
  }

  GestureRecognizerFactoryWithHandlers<TapGestureRecognizer> _tapFactory() {
    return GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
      TapGestureRecognizer.new,
      (recognizer) {
        recognizer.onTapUp = (details) {
          if (_tool != BoardTool.shuttle) return;
          final norm = _normalize(details.localPosition);
          _saveHistory();
          setState(() {
            _elements = [
              ..._elements.where((e) => e is! ShuttleMarker),
              ShuttleMarker(position: norm),
            ];
          });
        };
      },
    );
  }

  // ── build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tacticalBoard),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isSequenceMode ? Icons.movie : Icons.movie_outlined,
              color: _isSequenceMode
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
            tooltip: l10n.sequenceMode,
            onPressed: _isSequenceMode ? _exitSequenceMode : _enterSequenceMode,
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l10n.help,
            onPressed: () => TacticalBoardHelpDialog.show(context),
          ),
        ],
      ),
      body: ResponsiveCenter(
        maxWidth: 960,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 720),
                  child: AspectRatio(
                    aspectRatio: _courtAspectRatio,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        _courtSize = constraints.biggest;
                        return Stack(
                          children: [
                            const CustomPaint(
                              size: Size.infinite,
                              painter: CourtPainter(
                                lineColor: Colors.white,
                                courtColor: Color(0xFF1B5E20),
                              ),
                            ),
                            AbsorbPointer(
                              absorbing: _isPlaying,
                              child: RawGestureDetector(
                                behavior: HitTestBehavior.opaque,
                                gestures: {
                                  LongPressGestureRecognizer:
                                      _longPressFactory(),
                                  TapGestureRecognizer: _tapFactory(),
                                  PanGestureRecognizer: _panFactory(),
                                },
                                child: CustomPaint(
                                  size: Size.infinite,
                                  painter: BoardPainter(
                                    elements: _elements,
                                    currentStroke: _currentStroke,
                                    arrowPreviewStart: _arrowStart,
                                    arrowPreviewEnd: _arrowCurrent,
                                    previewColor: _color,
                                  ),
                                ),
                              ),
                            ),
                            ..._markers.map((marker) {
                              const r = 18.0;
                              final px = marker.position.dx * _courtSize.width;
                              final py = marker.position.dy * _courtSize.height;
                              return Positioned(
                                left: px - r,
                                top: py - r,
                                child: _MarkerToken(marker: marker, radius: r),
                              );
                            }),
                            if (_shuttle case final s?)
                              Positioned(
                                left: s.position.dx * _courtSize.width - 18,
                                top: s.position.dy * _courtSize.height - 18,
                                child: const _ShuttleToken(),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            if (_isSequenceMode)
              SequenceBar(
                frameCount: _sequence.length,
                loadedFrameIndex: _loadedFrameIndex,
                isPlaying: _isPlaying,
                onAddStep: _addStep,
                onPlay: _startPlayback,
                onStop: _stopPlayback,
                onSelectFrame: _loadFrame,
                onExit: _exitSequenceMode,
              ),
            BoardToolbar(
              activeTool: _tool,
              activeColor: _color,
              canUndo: _history.isNotEmpty,
              canRedo: _redoStack.isNotEmpty,
              strokeColors: _strokeColors,
              onToolSelected: (tool) => setState(() {
                _tool = tool;
                _arrowStart = null;
                _arrowCurrent = null;
              }),
              onColorSelected: (color) => setState(() => _color = color),
              onUndo: _undo,
              onRedo: _redo,
              onClear: _clearBoard,
            ),
          ],
        ),
      ),
    );
  }
}

class _ShuttleToken extends StatelessWidget {
  const _ShuttleToken();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.95),
          border: Border.all(color: const Color(0xFFFFC107), width: 2.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black45,
              blurRadius: 5,
              offset: Offset(1, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Image.asset(
          'assets/images/shuttlecock.png',
          width: 22,
          height: 22,
        ),
      ),
    );
  }
}

class _MarkerToken extends StatelessWidget {
  const _MarkerToken({required this.marker, required this.radius});

  final PlayerMarker marker;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: marker.color,
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 4,
              offset: Offset(1, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          marker.label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 11,
            height: 1,
          ),
        ),
      ),
    );
  }
}
