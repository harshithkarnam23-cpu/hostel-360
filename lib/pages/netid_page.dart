import 'dart:async';
import 'dart:math' as math;

import 'package:hostel_360/pages/password_page.dart';
import 'package:hostel_360/widgets/from_footer.dart';
import 'package:hostel_360/widgets/indian_texture_backdrop.dart';
import 'package:hostel_360/widgets/status_capsule.dart';
import 'package:material_ui/material_ui.dart';

/// NetID login page inspired by Hairline UI's `@hairline/username` component.
class NetIdPage extends StatefulWidget {
  const NetIdPage({
    super.key,
    this.existingNetIds = defaultExistingNetIds,
    this.onNext,
  });

  /// Known NetIDs allowed to proceed to the password step.
  static const Set<String> defaultExistingNetIds = {'tu0001'};

  final Set<String> existingNetIds;
  final ValueChanged<String>? onNext;

  @override
  State<NetIdPage> createState() => _NetIdPageState();
}

enum _Pose { hope, joy, sad }

enum _Phase { empty, invalid, short, checking, found, notFound }

class _PenguinGeo {
  const _PenguinGeo({
    required this.asset,
    required this.w,
    required this.h,
    required this.boardX,
    required this.boardY,
    required this.boardW,
    required this.boardH,
    required this.boardAngleDeg,
  });

  final String asset;
  final double w;
  final double h;
  final double boardX;
  final double boardY;
  final double boardW;
  final double boardH;
  final double boardAngleDeg;
}

const Map<_Pose, _PenguinGeo> _handleGeo = {
  _Pose.hope: _PenguinGeo(
    asset: 'assets/penguins/hope.webp',
    w: 193,
    h: 241,
    boardX: 96,
    boardY: 154.7,
    boardW: 140.1,
    boardH: 70.8,
    boardAngleDeg: 0,
  ),
  _Pose.joy: _PenguinGeo(
    asset: 'assets/penguins/joy.webp',
    w: 198,
    h: 244,
    boardX: 98.5,
    boardY: 139.9,
    boardW: 152.5,
    boardH: 73.1,
    boardAngleDeg: -2.9,
  ),
  _Pose.sad: _PenguinGeo(
    asset: 'assets/penguins/sad.webp',
    w: 186,
    h: 248,
    boardX: 93.2,
    boardY: 165.9,
    boardW: 125.8,
    boardH: 66,
    boardAngleDeg: 0,
  ),
};

class _NetIdPageState extends State<NetIdPage>
    with SingleTickerProviderStateMixin {
  static const int _exactLength = 6;
  static const String _penguinName = 'Handle';
  static final RegExp _netIdPattern = RegExp(r'^[a-z]{2}[0-9]{4}$');
  static final RegExp _partialPattern =
      RegExp(r'^([a-z]{1,2}|[a-z]{2}[0-9]{1,3})$');

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  late final AnimationController _notFoundShakeController;
  Timer? _checkTimer;

  String _value = '';
  String? _checkedNetId;
  bool _checkedExists = false;
  CapsuleStatus _capsuleStatus = CapsuleStatus.idle;

  @override
  void initState() {
    super.initState();
    _notFoundShakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    _notFoundShakeController.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _setValue(String raw) {
    final next = raw.toLowerCase();
    if (_controller.text != next) {
      _controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
    _checkTimer?.cancel();
    setState(() {
      _value = next;
      if (_capsuleStatus != CapsuleStatus.idle) {
        _capsuleStatus = CapsuleStatus.idle;
      }
    });

    if (!_netIdPattern.hasMatch(next)) return;

    _checkTimer = Timer(const Duration(milliseconds: 280), () {
      if (!mounted) return;
      final exists = widget.existingNetIds.contains(next);
      setState(() {
        _checkedNetId = next;
        _checkedExists = exists;
      });
      if (!exists) {
        _notFoundShakeController.forward(from: 0);
      }
    });
  }

  _Phase get _phase {
    if (_value.isEmpty) return _Phase.empty;
    if (_netIdPattern.hasMatch(_value)) {
      if (_checkedNetId != _value) return _Phase.checking;
      return _checkedExists ? _Phase.found : _Phase.notFound;
    }
    if (_value.length < _exactLength && _partialPattern.hasMatch(_value)) {
      return _Phase.short;
    }
    return _Phase.invalid;
  }

  Future<void> _submit() async {
    if (_phase != _Phase.found ||
        _capsuleStatus == CapsuleStatus.working ||
        _capsuleStatus == CapsuleStatus.done) {
      return;
    }
    final netId = _value;
    setState(() => _capsuleStatus = CapsuleStatus.working);

    await Future<void>.delayed(const Duration(milliseconds: 480));
    if (!mounted) return;
    setState(() => _capsuleStatus = CapsuleStatus.done);

    await Future<void>.delayed(const Duration(milliseconds: 1250));
    if (!mounted) return;
    widget.onNext?.call(netId);
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PasswordPage(netId: netId),
      ),
    );
    if (mounted) {
      setState(() => _capsuleStatus = CapsuleStatus.idle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? const Color(0xFF0B0D10) : const Color(0xFFF8F9FA);
    final borderColor =
        isDark ? const Color(0xFF252A33) : const Color(0xFFE8EAED);
    final foreground =
        isDark ? const Color(0xFFE8EAED) : const Color(0xFF202124);
    final mutedForeground =
        isDark ? const Color(0xFF9AA0A6) : const Color(0xFF5F6368);

    final phase = _phase;
    final _Pose pose = phase == _Phase.found
        ? _Pose.joy
        : (phase == _Phase.invalid || phase == _Phase.notFound
            ? _Pose.sad
            : _Pose.hope);

    final mood = switch (phase) {
      _Phase.found => 'Ready to sign in',
      _Phase.notFound => 'Account not found',
      _Phase.checking => '$_penguinName is checking...',
      _Phase.invalid => '$_penguinName can’t write that',
      _Phase.short => 'A little longer',
      _Phase.empty => '$_penguinName will hold it up',
    };

    final errorText = phase == _Phase.notFound
        ? 'Account not found for $_value.'
        : (phase == _Phase.invalid
            ? 'Invalid format (e.g. ab1234).'
            : null);

    final buttonEnabled = phase == _Phase.found;

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      backgroundColor: bgColor,
      resizeToAvoidBottomInset: false,
      body: IndianTextureBackdrop(
        child: SafeArea(
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 28, 20, 24 + bottomInset),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AnimatedBuilder(
                          animation: _notFoundShakeController,
                          builder: (context, child) {
                            final t = _notFoundShakeController.value;
                            final dx = _notFoundShakeController.isAnimating
                                ? math.sin(t * math.pi * 4) * (1 - t) * 6.0
                                : 0.0;
                            return Transform.translate(
                              offset: Offset(dx, 0),
                              child: child,
                            );
                          },
                          child: _PenguinStage(
                            pose: pose,
                            signText: _value,
                            showTick: phase == _Phase.found,
                            showCross: phase == _Phase.notFound,
                            mood: mood,
                            isDark: isDark,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Sign in with NetID',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: -0.15,
                                  color: foreground,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Example: ab1234',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: mutedForeground,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _controller,
                                focusNode: _focusNode,
                                autocorrect: false,
                                enableSuggestions: false,
                                onChanged: _setValue,
                                onSubmitted: (_) => _submit(),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: foreground,
                                ),
                                decoration: InputDecoration(
                                  counterText: '',
                                  hintText: 'Enter NetID',
                                  hintStyle: TextStyle(
                                    color:
                                        mutedForeground.withValues(alpha: 0.65),
                                  ),
                                  filled: true,
                                  fillColor: isDark
                                      ? const Color(0xFF13161B)
                                      : Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 11,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: errorText != null
                                          ? const Color(0xFFEF4444)
                                          : borderColor,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: errorText != null
                                          ? const Color(0xFFEF4444)
                                          : foreground,
                                      width: 1.3,
                                    ),
                                  ),
                                ),
                              ),
                              if (errorText != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  errorText,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFEF4444),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              StatusCapsuleButton(
                                status: _capsuleStatus,
                                label: 'Next',
                                workingLabel: 'Checking...',
                                doneLabel: 'Verified',
                                onPressed: buttonEnabled ? _submit : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Align(
                alignment: Alignment.bottomCenter,
                child: FromSrmHostelsFooter(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PenguinStage extends StatelessWidget {
  const _PenguinStage({
    required this.pose,
    required this.signText,
    required this.showTick,
    required this.showCross,
    required this.mood,
    required this.isDark,
  });

  static const double _sceneW = 364;
  static const double _sceneH = 176;
  static const double _ground = 172;
  static const double _oursX = 182;
  static const double _oursH = 124;

  final _Pose pose;
  final String signText;
  final bool showTick;
  final bool showCross;
  final String mood;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final stageBase =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF18181B);
    final stageFg = isDark ? const Color(0xFF18181B) : Colors.white;

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          color: stageBase,
          border: Border.all(
            color: stageFg.withValues(alpha: 0.12),
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: AspectRatio(
          aspectRatio: _sceneW / _sceneH,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _IceStagePainter(foreground: stageFg),
                ),
              ),
              Positioned.fill(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: _sceneW,
                    height: _sceneH,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final p in const [_Pose.hope, _Pose.joy, _Pose.sad])
                          _PenguinSprite(
                            geo: _handleGeo[p]!,
                            x: _oursX,
                            h: _oursH,
                            ground: _ground,
                            text: signText,
                            showTick: p == _Pose.joy && showTick,
                            showCross: p == _Pose.sad && showCross,
                            opacity: p == pose ? 1 : 0,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 14,
                top: 12,
                right: 110,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        ...previousChildren,
                        ?currentChild,
                      ],
                    );
                  },
                  child: Text(
                    mood,
                    key: ValueKey(mood),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: stageFg.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PenguinSprite extends StatelessWidget {
  const _PenguinSprite({
    required this.geo,
    required this.x,
    required this.h,
    required this.ground,
    required this.text,
    required this.showTick,
    required this.showCross,
    required this.opacity,
  });

  final _PenguinGeo geo;
  final double x;
  final double h;
  final double ground;
  final String text;
  final bool showTick;
  final bool showCross;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final k = h / geo.h;
    final w = geo.w * k;
    return Positioned(
      left: x - w / 2,
      top: ground - h,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        opacity: opacity,
        child: _PenguinBoardOverlay(
          geo: geo,
          h: h,
          text: text,
          showTick: showTick,
          showCross: showCross,
        ),
      ),
    );
  }
}

class _PenguinBoardOverlay extends StatelessWidget {
  const _PenguinBoardOverlay({
    required this.geo,
    required this.h,
    required this.text,
    required this.showTick,
    required this.showCross,
  });

  final _PenguinGeo geo;
  final double h;
  final String text;
  final bool showTick;
  final bool showCross;

  @override
  Widget build(BuildContext context) {
    final k = h / geo.h;
    final w = geo.w * k;
    final len = math.max(1, text.length);
    final fontSize = math.min(17.0, ((geo.boardW * k * 0.82) / len) * 1.6);

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Image.asset(
              geo.asset,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
          ),
          Positioned(
            left: (geo.boardX - geo.boardW / 2) * k,
            top: (geo.boardY - geo.boardH / 2) * k,
            width: geo.boardW * k,
            height: geo.boardH * k,
            child: Transform.rotate(
              angle: geo.boardAngleDeg * math.pi / 180,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      color: const Color(0xFF27272A),
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Positioned(
                    right: -4,
                    top: -4,
                    child: AnimatedScale(
                      scale: (showTick || showCross) ? 1 : 0.3,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutBack,
                      child: AnimatedOpacity(
                        opacity: (showTick || showCross) ? 1 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: showCross
                                ? const Color(0xFFEF4444)
                                : const Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            showCross
                                ? Icons.close_rounded
                                : Icons.check_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IceStagePainter extends CustomPainter {
  const _IceStagePainter({required this.foreground});

  final Color foreground;

  @override
  void paint(Canvas canvas, Size size) {
    final glowRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.bottomCenter,
        radius: 0.75,
        colors: [
          foreground.withValues(alpha: 0.24),
          Colors.transparent,
        ],
      ).createShader(glowRect);
    canvas.drawRect(glowRect, glowPaint);

    final dot1 = Paint()..color = foreground.withValues(alpha: 0.25);
    for (double x = 0; x < size.width; x += 46) {
      for (double y = 0; y < size.height; y += 38) {
        canvas.drawCircle(Offset(x, y), 1.0, dot1);
      }
    }

    final dot2 = Paint()..color = foreground.withValues(alpha: 0.16);
    for (double x = 14; x < size.width; x += 31) {
      for (double y = 9; y < size.height; y += 27) {
        canvas.drawCircle(Offset(x, y), 1.0, dot2);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _IceStagePainter oldDelegate) =>
      oldDelegate.foreground != foreground;
}
