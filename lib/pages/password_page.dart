import 'dart:async';
import 'dart:math' as math;

import 'package:hostel_360/pages/app_shell.dart';
import 'package:hostel_360/services/session_service.dart';
import 'package:hostel_360/widgets/from_footer.dart';
import 'package:hostel_360/widgets/hide_chameleon.dart';
import 'package:hostel_360/widgets/indian_texture_backdrop.dart';
import 'package:hostel_360/widgets/status_capsule.dart';
import 'package:material_ui/material_ui.dart';

/// Enter Password login page transformed from Hairline UI's
/// `@hairline/create-password` (`Hide` chameleon stage + mouth-open tongue flick).
class PasswordPage extends StatefulWidget {
  const PasswordPage({
    super.key,
    required this.netId,
  });

  final String netId;

  @override
  State<PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends State<PasswordPage>
    with SingleTickerProviderStateMixin {
  static const Map<String, Set<String>> _testUsers = {
    'tu0001': {'password1', 'password 1'},
  };

  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey _overlayKey = GlobalKey();
  final GlobalKey _rigKey = GlobalKey();
  final GlobalKey _eyeButtonKey = GlobalKey();
  final GlobalKey _signInButtonKey = GlobalKey();

  late final AnimationController _tongueController;
  Timer? _startleTimer;

  Offset? _tongueFrom;
  Offset? _tongueTo;
  VoidCallback? _onTongueTouch;
  bool _tongueTouched = false;

  String _password = '';
  bool _obscure = true;
  bool _startled = false;
  bool _alarm = false;
  String? _errorText;
  int _startleTrigger = 0;
  int _winkTrigger = 0;
  CapsuleStatus _status = CapsuleStatus.idle;

  @override
  void initState() {
    super.initState();
    _tongueController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    )..addListener(_onTongueTick);
  }

  @override
  void dispose() {
    _startleTimer?.cancel();
    _tongueController.removeListener(_onTongueTick);
    _tongueController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onTongueTick() {
    if (!_tongueTouched && _tongueController.value >= 0.45) {
      _tongueTouched = true;
      _onTongueTouch?.call();
      _onTongueTouch = null;
    }
  }

  void _flickTongueTo(GlobalKey targetKey, VoidCallback onTouch) {
    final overlayBox =
        _overlayKey.currentContext?.findRenderObject() as RenderBox?;
    final rigBox = _rigKey.currentContext?.findRenderObject() as RenderBox?;
    final targetBox =
        targetKey.currentContext?.findRenderObject() as RenderBox?;

    if (overlayBox == null || rigBox == null || targetBox == null) {
      onTouch();
      return;
    }

    // HIDE_GEO.mouth = (12.5 / 539, 151 / 291) inside rigBox
    final mouthGlobal = rigBox.localToGlobal(
      Offset(rigBox.size.width * (14.5 / 539), rigBox.size.height * (151 / 291)),
    );
    final targetGlobal = targetBox.localToGlobal(
      Offset(targetBox.size.width / 2, targetBox.size.height / 2),
    );

    setState(() {
      _tongueFrom = overlayBox.globalToLocal(mouthGlobal);
      _tongueTo = overlayBox.globalToLocal(targetGlobal);
      _tongueTouched = false;
      _onTongueTouch = onTouch;
    });
    _tongueController.forward(from: 0);
  }

  void _onChanged(String next) {
    final wasLong = _password.length >= 4;
    setState(() {
      _password = next;
      _alarm = false;
      _errorText = null;
      if (_status != CapsuleStatus.idle) {
        _status = CapsuleStatus.idle;
      }
      if (next.isEmpty && wasLong) {
        _startled = true;
        _startleTrigger++;
        _startleTimer?.cancel();
        _startleTimer = Timer(const Duration(milliseconds: 1600), () {
          if (mounted) setState(() => _startled = false);
        });
      } else if (next.isNotEmpty) {
        _startled = false;
      }
    });
  }

  void _toggleObscure() {
    _flickTongueTo(_eyeButtonKey, () {
      if (mounted) setState(() => _obscure = !_obscure);
    });
  }

  void _triggerSignIn() {
    if (_password.isEmpty ||
        _status == CapsuleStatus.working ||
        _status == CapsuleStatus.done) {
      return;
    }
    _flickTongueTo(_signInButtonKey, () {
      if (mounted) _signIn();
    });
  }

  bool _isValidCredential(String netId, String password) {
    final validPasswords = _testUsers[netId];
    if (validPasswords == null) return false;
    return validPasswords.contains(password);
  }

  Future<void> _signIn() async {
    if (_password.isEmpty || _status == CapsuleStatus.working) return;
    setState(() {
      _status = CapsuleStatus.working;
      _alarm = false;
      _errorText = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 520));
    if (!mounted) return;

    if (!_isValidCredential(widget.netId, _password)) {
      setState(() {
        _status = CapsuleStatus.failed;
        _alarm = true;
        _errorText = 'Incorrect password. Try again.';
      });
      return;
    }

    setState(() {
      _status = CapsuleStatus.done;
      _winkTrigger++;
    });

    await SessionService.saveLoggedInNetId(widget.netId);
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    await Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppShell(netId: widget.netId),
      ),
      (_) => false,
    );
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

    final hasText = _password.isNotEmpty;
    final exposed = !_obscure && hasText;
    final camo = hasText ? (_password.length / 8).clamp(0.25, 1.0) : 0.0;
    final lookProgress =
        hasText ? ((_password.length / 12).clamp(0.0, 1.0) * 0.9 - 0.35) : -0.3;

    final mood = _status == CapsuleStatus.done
        ? 'Hide is safe with you'
        : _alarm
            ? 'Wrong password'
            : _startled
                ? 'Hey! I was hiding.'
                : exposed
                    ? 'Hide feels exposed'
                    : camo >= 1.0
                        ? 'Where did Hide go?'
                        : hasText
                            ? 'Hide is blending in'
                            : 'Hide is keeping watch';

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      backgroundColor: bgColor,
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: foreground),
      ),
      body: IndianTextureBackdrop(
        child: Stack(
          key: _overlayKey,
          children: [
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HideChameleonStage(
                          rigKey: _rigKey,
                          camo: camo,
                          exposed: exposed,
                          alarm: _alarm,
                          mood: mood,
                          lookProgress: lookProgress,
                          winkTrigger: _winkTrigger,
                          startleTrigger: _startleTrigger,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Enter your password',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: -0.15,
                                  color: foreground,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Signing in as ${widget.netId}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: mutedForeground,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _passwordController,
                                obscureText: _obscure,
                                enabled: _status != CapsuleStatus.working &&
                                    _status != CapsuleStatus.done,
                                onChanged: _onChanged,
                                onSubmitted: (_) => _triggerSignIn(),
                                style:
                                    TextStyle(fontSize: 14, color: foreground),
                                decoration: InputDecoration(
                                  hintText: 'Enter password',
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
                                  suffixIcon: IconButton(
                                    key: _eyeButtonKey,
                                    tooltip: _obscure
                                        ? 'Show password'
                                        : 'Hide password',
                                    onPressed: _toggleObscure,
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 18,
                                      color: mutedForeground,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: _errorText != null
                                          ? const Color(0xFFEF4444)
                                          : borderColor,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: _errorText != null
                                          ? const Color(0xFFEF4444)
                                          : foreground,
                                      width: 1.3,
                                    ),
                                  ),
                                ),
                              ),
                              if (_errorText != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  _errorText!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFEF4444),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              StatusCapsuleButton(
                                key: _signInButtonKey,
                                status: _status,
                                label: 'Sign in',
                                workingLabel: 'Signing in...',
                                doneLabel: 'Signed in',
                                onPressed: hasText ? _triggerSignIn : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FromSrmHostelsFooter(),
              ),
            ),

            // Hide's tongue shooting from open mouth to the clicked button
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _tongueController,
                  builder: (context, _) {
                    if (!_tongueController.isAnimating ||
                        _tongueFrom == null ||
                        _tongueTo == null) {
                      return const SizedBox.shrink();
                    }
                    return CustomPaint(
                      painter: _TonguePainter(
                        progress: _tongueController.value,
                        from: _tongueFrom!,
                        to: _tongueTo!,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TonguePainter extends CustomPainter {
  const _TonguePainter({
    required this.progress,
    required this.from,
    required this.to,
  });

  final double progress;
  final Offset from;
  final Offset to;

  static const Color _tongueColor = Color(0xFFEE869A);
  static const Color _tongueHighlight = Color(0xFFFAD0D8);
  static const Color _tongueLineColor = Color(0xFF9E4757);

  @override
  void paint(Canvas canvas, Size size) {
    // 0..0.45 rapid elastic shoot out, 0.45..1.0 snap back into mouth
    final double extend;
    if (progress <= 0.45) {
      final t = (progress / 0.45).clamp(0.0, 1.0);
      extend = 1.0 - math.pow(1.0 - t, 3).toDouble();
    } else {
      final t = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
      extend = 1.0 - (t * t);
    }

    if (extend <= 0.02) return;

    final tip = Offset.lerp(from, to, extend)!;
    final delta = tip - from;
    final len = delta.distance;
    if (len < 2.0) return;

    final dir = delta / len;
    final perp = Offset(-dir.dy, dir.dx);

    // Straight, solid tapered tongue shaft (no unnecessary bend)
    const baseHalfW = 2.0;
    const neckHalfW = 1.4;
    final shaftEnd = tip - dir * 3.5;

    final shaftPath = Path()
      ..moveTo(from.dx + perp.dx * baseHalfW, from.dy + perp.dy * baseHalfW)
      ..lineTo(
        shaftEnd.dx + perp.dx * neckHalfW,
        shaftEnd.dy + perp.dy * neckHalfW,
      )
      ..lineTo(
        shaftEnd.dx - perp.dx * neckHalfW,
        shaftEnd.dy - perp.dy * neckHalfW,
      )
      ..lineTo(from.dx - perp.dx * baseHalfW, from.dy - perp.dy * baseHalfW)
      ..close();

    canvas.drawPath(shaftPath, Paint()..color = _tongueColor);

    // Subtle highlight & center crease along the straight tongue
    canvas.drawLine(
      from + perp * 0.5,
      shaftEnd + perp * 0.35,
      Paint()
        ..color = _tongueHighlight.withValues(alpha: 0.45)
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      from,
      shaftEnd,
      Paint()
        ..color = _tongueLineColor.withValues(alpha: 0.5)
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );

    // Sleek rounded club-shaped sticky tongue tip
    final angle = math.atan2(dir.dy, dir.dx);
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(angle);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 9.0, height: 7.0),
      Paint()..color = _tongueColor,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-0.8, -1.1), width: 4.6, height: 2.2),
      Paint()..color = _tongueHighlight.withValues(alpha: 0.55),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TonguePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.from != from ||
      oldDelegate.to != to;
}
