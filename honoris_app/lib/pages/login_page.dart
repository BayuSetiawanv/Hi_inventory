import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../pages/home_page.dart'; // pastikan ini ada

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final FocusNode _usernameFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  bool _isUsernameFocus = false;
  bool _isPasswordFocus = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _usernameFocusNode.addListener(() {
      setState(() {
        _isUsernameFocus = _usernameFocusNode.hasFocus;
      });
    });
    _passwordFocusNode.addListener(() {
      setState(() {
        _isPasswordFocus = _passwordFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _onLoginPressed() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _error = null);

    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    final userData = await AuthService.login(username, password);

    if (userData != null) {
      final role = (userData['role'] ?? 'user').toString().toLowerCase();

      // Simpan ke provider (gunakan role atau token, bukan password!)
      await ref.read(authProvider.notifier).login(
        userData['username'] ?? username,
        role,
      );

      // SELALU arahkan ke HomePage (menu akan menyesuaikan role)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else {
      setState(() {
        _error = 'Username atau password salah';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: TeddyBearWidget(
                        isPasswordFocus: _isPasswordFocus,
                        isUsernameFocus: _isUsernameFocus,
                        key: ValueKey('${_isPasswordFocus}_${_isUsernameFocus}'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'HONORIS INVENTORY',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Colors.blue.shade800,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _usernameController,
                      focusNode: _usernameFocusNode,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Username wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      focusNode: _passwordFocusNode,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock),
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Password wajib diisi' : null,
                    ),
                    const SizedBox(height: 24),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _onLoginPressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade800,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Login', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Widget TeddyBear animasi
class TeddyBearWidget extends StatelessWidget {
  final bool isPasswordFocus;
  final bool isUsernameFocus;
  const TeddyBearWidget({
    required this.isPasswordFocus,
    required this.isUsernameFocus,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      width: 180,
      child: CustomPaint(
        painter: _TeddyBearPainter(
          isPasswordFocus: isPasswordFocus,
          isUsernameFocus: isUsernameFocus,
        ),
      ),
    );
  }
}

class _TeddyBearPainter extends CustomPainter {
  final bool isPasswordFocus;
  final bool isUsernameFocus;

  _TeddyBearPainter({
    required this.isPasswordFocus,
    required this.isUsernameFocus,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bodyPaint = Paint()..color = const Color(0xFFD2A679);
    final earPaint = Paint()..color = const Color(0xFFD2A679);
    final innerEarPaint = Paint()..color = const Color(0xFFF5E6CC);
    final facePaint = Paint()..color = const Color(0xFFF5E6CC);
    final eyePaint = Paint()..color = Colors.black;
    final handPaint = Paint()..color = const Color(0xFFD2A679);
    final nosePaint = Paint()..color = Colors.brown;
    final mouthPaint = Paint()
      ..color = Colors.brown
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Body
    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.25, size.height * 0.45,
          size.width * 0.5, size.height * 0.38),
      bodyPaint,
    );

    // Head
    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.18, size.height * 0.18,
          size.width * 0.64, size.height * 0.44),
      bodyPaint,
    );

    // Ears
    canvas.drawOval(Rect.fromLTWH(size.width * 0.08, size.height * 0.13,
        size.width * 0.22, size.height * 0.22), earPaint);
    canvas.drawOval(Rect.fromLTWH(size.width * 0.70, size.height * 0.13,
        size.width * 0.22, size.height * 0.22), earPaint);
    canvas.drawOval(Rect.fromLTWH(size.width * 0.13, size.height * 0.19,
        size.width * 0.12, size.height * 0.12), innerEarPaint);
    canvas.drawOval(Rect.fromLTWH(size.width * 0.75, size.height * 0.19,
        size.width * 0.12, size.height * 0.12), innerEarPaint);

    // Face
    canvas.drawOval(Rect.fromLTWH(size.width * 0.32, size.height * 0.38,
        size.width * 0.36, size.height * 0.18), facePaint);

    // Eyes
    if (isPasswordFocus) {
      // Mata tertutup (garis)
      canvas.drawLine(
        Offset(size.width * 0.42, size.height * 0.48),
        Offset(size.width * 0.46, size.height * 0.48),
        eyePaint..strokeWidth = 3,
      );
      canvas.drawLine(
        Offset(size.width * 0.62, size.height * 0.48),
        Offset(size.width * 0.66, size.height * 0.48),
        eyePaint..strokeWidth = 3,
      );
    } else {
      // Mata terbuka (lingkaran)
      canvas.drawCircle(
          Offset(size.width * 0.44, size.height * 0.48), 7, eyePaint);
      canvas.drawCircle(
          Offset(size.width * 0.64, size.height * 0.48), 7, eyePaint);
      if (isUsernameFocus) {
        // Highlight pupil
        final pupilPaint = Paint()..color = Colors.white;
        canvas.drawCircle(
            Offset(size.width * 0.44, size.height * 0.48), 2.5, pupilPaint);
        canvas.drawCircle(
            Offset(size.width * 0.64, size.height * 0.48), 2.5, pupilPaint);
      }
    }

    // Nose
    canvas.drawOval(
        Rect.fromLTWH(size.width * 0.52, size.height * 0.53, 14, 10), nosePaint);

    // Mouth
    canvas.drawArc(
      Rect.fromLTWH(size.width * 0.50, size.height * 0.56, 20, 12),
      0.1,
      3.0,
      false,
      mouthPaint,
    );

    // Handsxam
    if (isPasswordFocus) {
      canvas.drawOval(
          Rect.fromLTWH(size.width * 0.32, size.height * 0.42, 38, 22),
          handPaint);
      canvas.drawOval(
          Rect.fromLTWH(size.width * 0.60, size.height * 0.42, 38, 22),
          handPaint);
    } else {
      canvas.drawOval(
          Rect.fromLTWH(size.width * 0.13, size.height * 0.56, 38, 22),
          handPaint);
      canvas.drawOval(
          Rect.fromLTWH(size.width * 0.69, size.height * 0.56, 38, 22),
          handPaint);
    }

    // Feet
    canvas.drawOval(
        Rect.fromLTWH(size.width * 0.32, size.height * 0.80, 32, 28), bodyPaint);
    canvas.drawOval(
        Rect.fromLTWH(size.width * 0.56, size.height * 0.80, 32, 28), bodyPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
