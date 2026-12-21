import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:dio/dio.dart';

// Change this to your backend address:
//   real phone / any device -> 'http://<server-ip>:1230'
//   Android emulator + backend on your PC -> 'http://10.0.2.2:1230'
// On web, call the API on the same machine that served the page.
// On phone/desktop, use the server address.
final String baseUrl =
    kIsWeb ? 'http://${Uri.base.host}:1230' : 'http://server-1:1230';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sodamony',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Welcome'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

enum StatusType { idle, success, error }

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  String status = "Sign in or create a new account";
  StatusType statusType = StatusType.idle;
  String? loadingAction; // 'in' or 'up' while a request is running
  bool obscurePassword = true;

  final TextEditingController controller_username = TextEditingController();
  final TextEditingController controller_password = TextEditingController();

  final Dio dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 8),
  ));

  late final AnimationController _introController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  static const Color purple = Color(0xFF7F00FF);
  static const Color pink = Color(0xFFE100FF);

  @override
  void dispose() {
    controller_username.dispose();
    controller_password.dispose();
    _introController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(parent: _introController, curve: Curves.easeOut);
    final slide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _introController, curve: Curves.easeOutCubic));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4A00E0), purple, Color(0xFFFF6FD8)],
          ),
        ),
        child: Stack(
          children: [
            // Decorative bubbles
            _bubble(top: -60, left: -40, size: 200),
            _bubble(top: 120, right: -70, size: 160),
            _bubble(bottom: -80, left: 30, size: 240),
            _bubble(bottom: 140, right: 40, size: 70),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: FadeTransition(
                    opacity: fade,
                    child: SlideTransition(
                      position: slide,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: _card(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Logo
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [purple, pink]),
              boxShadow: [
                BoxShadow(
                  color: purple.withValues(alpha: 0.4),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.lock_person_rounded,
                color: Colors.white, size: 42),
          ),
          const SizedBox(height: 18),
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2D1B4E),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Good to see you 👋",
            style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 28),

          _inputField(
            controller: controller_username,
            label: "Username",
            icon: Icons.person_rounded,
          ),
          const SizedBox(height: 16),
          _inputField(
            controller: controller_password,
            label: "Password",
            icon: Icons.key_rounded,
            obscure: obscurePassword,
            suffix: IconButton(
              icon: Icon(obscurePassword
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded),
              color: Colors.grey.shade600,
              onPressed: () =>
                  setState(() => obscurePassword = !obscurePassword),
            ),
          ),
          const SizedBox(height: 28),

          _signInButton(),
          const SizedBox(height: 14),
          _signUpButton(),
          const SizedBox(height: 24),

          _statusBox(),
        ],
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: purple),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF5F0FF),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: purple, width: 2),
        ),
      ),
    );
  }

  Widget _signInButton() {
    final busy = loadingAction != null;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [purple, pink]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: purple.withValues(alpha: 0.45),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: busy ? null : on_sign_in,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white70,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
          icon: loadingAction == 'in'
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
                )
              : const Icon(Icons.login_rounded),
          label: const Text(
            "Sign in",
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  Widget _signUpButton() {
    final busy = loadingAction != null;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton.icon(
        onPressed: busy ? null : on_sign_up,
        style: OutlinedButton.styleFrom(
          foregroundColor: purple,
          side: const BorderSide(color: purple, width: 2),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        icon: loadingAction == 'up'
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: purple),
              )
            : const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          "Create account",
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _statusBox() {
    Color bg;
    Color fg;
    IconData icon;
    switch (statusType) {
      case StatusType.success:
        bg = const Color(0xFFE6F9EE);
        fg = const Color(0xFF1E8E4E);
        icon = Icons.check_circle_rounded;
        break;
      case StatusType.error:
        bg = const Color(0xFFFFEBEE);
        fg = const Color(0xFFD32F2F);
        icon = Icons.error_rounded;
        break;
      case StatusType.idle:
        bg = const Color(0xFFF5F0FF);
        fg = Colors.grey.shade700;
        icon = Icons.info_rounded;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: Container(
        key: ValueKey('$statusType$status'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                status,
                style: TextStyle(color: fg, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- API

  void on_sign_in() async {
    final username = controller_username.text.trim();
    final password = controller_password.text;

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        status = "Please enter username and password";
        statusType = StatusType.error;
      });
      return;
    }

    setState(() => loadingAction = 'in');

    try {
      final r = await dio.post(
        '$baseUrl/sign_in',
        queryParameters: {
          'username': username,
          'password': password,
        },
        options: Options(validateStatus: (s) => true),
      );

      if (r.statusCode == 202) {
        status = "Song Sodamony Success";
        statusType = StatusType.success;
        print("Login Success");
      } else if (r.statusCode == 401) {
        status = "Login Failed: invalid username or password";
        statusType = StatusType.error;
        print("Login Failed: invalid username or password");
      } else {
        status = "Login Failed";
        statusType = StatusType.error;
        print("Login Failed");
      }
    } on DioException catch (e) {
      status = "Login Failed: ${e.message}";
      statusType = StatusType.error;
      print("Login Failed: ${e.message}");
    }

    if (!mounted) return;
    setState(() => loadingAction = null);
  }

  void on_sign_up() async {
    final username = controller_username.text.trim();
    final password = controller_password.text;

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        status = "Please enter username and password";
        statusType = StatusType.error;
      });
      return;
    }

    setState(() => loadingAction = 'up');

    try {
      final r = await dio.post(
        '$baseUrl/sign_up',
        queryParameters: {
          'username': username,
          'password': password,
        },
        options: Options(validateStatus: (s) => true),
      );

      if (r.statusCode == 201) {
        status = "Sign up Success";
        statusType = StatusType.success;
        print("Sign up Success");
      } else if (r.statusCode == 409) {
        status = "Sign up Failed: username already exists";
        statusType = StatusType.error;
        print("Sign up Failed: username already exists");
      } else {
        status = "Sign up Failed";
        statusType = StatusType.error;
        print("Sign up Failed");
      }
    } on DioException catch (e) {
      status = "Sign up Failed: ${e.message}";
      statusType = StatusType.error;
      print("Sign up Failed: ${e.message}");
    }

    if (!mounted) return;
    setState(() => loadingAction = null);
  }
}