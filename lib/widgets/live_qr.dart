import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

/// Controller for [HairlineLiveQr] exposing live countdown progress and
/// programmatic reload without tapping the QR itself.
class HairlineLiveQrController extends ChangeNotifier {
  static const int ttlSeconds = 30;

  int _secondsLeft = ttlSeconds;
  int _reloadNonce = 0;

  int get secondsLeft => _secondsLeft;
  double get progress => _secondsLeft / ttlSeconds;
  int get reloadNonce => _reloadNonce;

  void reload() {
    _reloadNonce++;
    _secondsLeft = ttlSeconds;
    notifyListeners();
  }

  void _setSecondsLeft(int value) {
    if (_secondsLeft == value) return;
    _secondsLeft = value;
    notifyListeners();
  }
}

/// Hairline UI `@hairline/live-qr` scannable rotating QR token widget.
///
/// Uses `package:qr` to encode an ISO/IEC 18004 scannable QR matrix:
/// - **Arrive**: the three finder eyes open, then dark tiles turn over in a
///   radial wave running outward from them.
/// - **Re-issue**: never blanks the code — only the tiles that differ turn
///   over in the same wave, briefly tinted with [tintColor] while edge-on.
class HairlineLiveQr extends StatefulWidget {
  const HairlineLiveQr({
    super.key,
    required this.seed,
    this.size = 152,
    this.disabled = false,
    this.tintColor = const Color(0xFF16A34A),
    this.controller,
    this.payloadBuilder,
  });

  final String seed;
  final double size;
  final bool disabled;
  final Color tintColor;
  final HairlineLiveQrController? controller;
  final String Function(int epoch)? payloadBuilder;

  @override
  State<HairlineLiveQr> createState() => _HairlineLiveQrState();
}

class _HairlineLiveQrState extends State<HairlineLiveQr>
    with SingleTickerProviderStateMixin {
  static const Duration _waveDuration = Duration(milliseconds: 460);

  late int _epoch;
  int _secondsLeft = HairlineLiveQrController.ttlSeconds;
  int _lastNonce = 0;
  Timer? _timer;

  late final AnimationController _anim;
  late int _grid;
  late List<bool> _prevModules;
  late List<bool> _currModules;
  bool _isArrive = true;

  @override
  void initState() {
    super.initState();
    _epoch = 1;
    _lastNonce = widget.controller?.reloadNonce ?? 0;
    widget.controller?.addListener(_onControllerChanged);

    final encoded = _encodeMatrix(_epoch);
    _grid = encoded.grid;
    _currModules = encoded.modules;
    _prevModules = List<bool>.filled(_grid * _grid, false);

    _anim = AnimationController(vsync: this, duration: _waveDuration)
      ..forward(from: 0);

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || widget.disabled) return;
      if (_secondsLeft <= 1) {
        _reissue();
      } else {
        _secondsLeft--;
        widget.controller?._setSecondsLeft(_secondsLeft);
      }
    });
  }

  @override
  void didUpdateWidget(covariant HairlineLiveQr oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      _lastNonce = widget.controller?.reloadNonce ?? 0;
      widget.controller?.addListener(_onControllerChanged);
    }
    if (oldWidget.seed != widget.seed) {
      _reissue();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    _timer?.cancel();
    _anim.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final ctrl = widget.controller;
    if (ctrl == null || widget.disabled) return;
    if (ctrl.reloadNonce != _lastNonce) {
      _lastNonce = ctrl.reloadNonce;
      _reissue();
    }
  }

  void _reissue() {
    _epoch++;
    final encoded = _encodeMatrix(_epoch);
    if (encoded.grid != _grid) {
      _grid = encoded.grid;
      _prevModules = List<bool>.filled(_grid * _grid, false);
      _isArrive = true;
    } else {
      _prevModules = _currModules;
      _isArrive = false;
    }
    _currModules = encoded.modules;
    _secondsLeft = HairlineLiveQrController.ttlSeconds;
    widget.controller?._setSecondsLeft(_secondsLeft);
    _anim.forward(from: 0);
    if (mounted) setState(() {});
  }

  ({int grid, List<bool> modules}) _encodeMatrix(int epoch) {
    final tag = epoch.toString().padLeft(3, '0');
    final data = widget.payloadBuilder?.call(epoch) ?? '${widget.seed}#$tag';
    final qrCode = QrCode(
      payload: QrPayload.fromString(data),
      errorCorrectLevel: QrErrorCorrectLevel.medium,
    );
    final qrImage = QrImage(qrCode);
    final n = qrImage.moduleCount;
    final modules = List<bool>.generate(n * n, (idx) {
      final r = idx ~/ n;
      final c = idx % n;
      return qrImage.isDark(r, c);
    });
    return (grid: n, modules: modules);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      opacity: widget.disabled ? 0.35 : 1.0,
      child: Container(
        width: widget.size,
        height: widget.size,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: AnimatedBuilder(
          animation: _anim,
          builder: (context, _) {
            return CustomPaint(
              painter: _LiveQrPainter(
                grid: _grid,
                prevModules: _prevModules,
                currModules: _currModules,
                progress: _anim.value,
                isArrive: _isArrive,
                inkColor: const Color(0xFF09090B),
                tintColor: widget.tintColor,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LiveQrPainter extends CustomPainter {
  const _LiveQrPainter({
    required this.grid,
    required this.prevModules,
    required this.currModules,
    required this.progress,
    required this.isArrive,
    required this.inkColor,
    required this.tintColor,
  });

  final int grid;
  final List<bool> prevModules;
  final List<bool> currModules;
  final double progress;
  final bool isArrive;
  final Color inkColor;
  final Color tintColor;

  bool _isEye(int r, int c) {
    bool inBox(int top, int left) =>
        r >= top && r < top + 7 && c >= left && c < left + 7;
    return inBox(0, 0) || inBox(0, grid - 7) || inBox(grid - 7, 0);
  }

  /// Normalized radial distance from nearest finder eye center (0.0 .. 1.0).
  double _eyeWaveOffset(int r, int c) {
    final eyes = [
      (3.0, 3.0),
      (3.0, grid - 4.0),
      (grid - 4.0, 3.0),
    ];
    double minDist = double.infinity;
    for (final (er, ec) in eyes) {
      final dr = r - er;
      final dc = c - ec;
      final d = math.sqrt(dr * dr + dc * dc);
      if (d < minDist) minDist = d;
    }
    return (minDist / (grid * 1.05)).clamp(0.0, 1.0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final tile = size.width / grid;
    final paint = Paint()..style = PaintingStyle.fill;

    for (int r = 0; r < grid; r++) {
      for (int c = 0; c < grid; c++) {
        final idx = r * grid + c;
        final prev = prevModules[idx];
        final curr = currModules[idx];
        final isEye = _isEye(r, c);

        if (isArrive && isEye) {
          if (!curr) continue;
          final t = Curves.easeOutBack
              .transform((progress / 0.28).clamp(0.0, 1.0))
              .clamp(0.0, 1.12);
          final cx = (c + 0.5) * tile;
          final cy = (r + 0.5) * tile;
          final half = (tile * 0.5) * t;
          paint.color = inkColor;
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(cx, cy),
              width: half * 2,
              height: half * 2,
            ),
            paint,
          );
          continue;
        }

        if (prev == curr) {
          if (!curr) continue;
          paint.color = inkColor;
          canvas.drawRect(
            Rect.fromLTWH(c * tile, r * tile, tile + 0.2, tile + 0.2),
            paint,
          );
          continue;
        }

        final waveDelay =
            (isArrive ? 0.14 : 0.0) + _eyeWaveOffset(r, c) * 0.48;
        final localT = ((progress - waveDelay) / 0.38).clamp(0.0, 1.0);
        final eased = Curves.easeOutCubic.transform(localT);

        final cosAngle = math.cos(math.pi * eased);
        final showCurr = cosAngle <= 0;
        final isDarkFace = showCurr ? curr : prev;
        if (!isDarkFace) continue;

        final scaleY = cosAngle.abs().clamp(0.08, 1.0);
        final edgeTint = (1.0 - cosAngle.abs()).clamp(0.0, 1.0);
        paint.color = Color.lerp(inkColor, tintColor, edgeTint * 0.85)!;

        final cx = (c + 0.5) * tile;
        final cy = (r + 0.5) * tile;
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: tile + 0.2,
            height: (tile + 0.2) * scaleY,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LiveQrPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.currModules != currModules ||
        oldDelegate.prevModules != prevModules ||
        oldDelegate.isArrive != isArrive ||
        oldDelegate.inkColor != inkColor ||
        oldDelegate.tintColor != tintColor;
  }
}
