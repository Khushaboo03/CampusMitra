import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../../services/firestore_service.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<AuthController>().login(_email.text, _password.text);
      if (mounted) {
        showAppSnackBar(context, 'Signed in successfully! Welcome to Campus Mitra.');
        if (Navigator.canPop(context)) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      }
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _quickLogin(String role) async {
    setState(() => _busy = true);
    try {
      await context.read<AuthController>().loginDemo(role);
      if (mounted) {
        showAppSnackBar(context, 'Signed in as $role (Virtual Device Demo)');
        if (Navigator.canPop(context)) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      }
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firestore = context.watch<FirestoreService>();

    return Scaffold(
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Card(
                    margin: const EdgeInsets.all(20),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Logo & Title
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFEBF3FB),
                              ),
                              child: const Icon(
                                Icons.school,
                                size: 48,
                                color: Color(0xFF0F4C81),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Smart Campus Navigator',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF0F4C81),
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '3D Indoor Navigation • Staff Location',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Virtual Device Mode Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: firestore.isLive
                                    ? Colors.green.shade50
                                    : Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: firestore.isLive
                                      ? Colors.green.shade200
                                      : Colors.blue.shade200,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    firestore.isLive
                                        ? Icons.cloud_done
                                        : Icons.devices,
                                    size: 14,
                                    color: firestore.isLive
                                        ? Colors.green.shade800
                                        : Colors.blue.shade800,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    firestore.isLive
                                        ? 'Cloud Firestore Live Mode'
                                        : 'Virtual Device Demo Ready',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: firestore.isLive
                                          ? Colors.green.shade900
                                          : Colors.blue.shade900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Email & Password Fields
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.text,
                              textCapitalization: TextCapitalization.none,
                              autocorrect: false,
                              enableSuggestions: false,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (v) =>
                                  (v == null || !v.contains('@'))
                                      ? 'Enter a valid email'
                                      : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _password,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Password',
                                prefixIcon: Icon(Icons.lock_outline),
                              ),
                              validator: (v) =>
                                  (v == null || v.length < 6)
                                      ? 'Minimum 6 characters'
                                      : null,
                            ),
                            const SizedBox(height: 20),

                            // Standard Login Button
                            ElevatedButton(
                              onPressed: _busy ? null : _submit,
                              child: _busy
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Login'),
                            ),
                            const SizedBox(height: 8),

                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const RegisterScreen(),
                                        ),
                                      );
                                    },
                              child: const Text('New user? Create an account'),
                            ),

                            const Divider(height: 28),

                            // 1-Tap Quick Demo Login Section for Android Studio Emulator
                            Text(
                              'Instant Virtual Device / 1-Tap Demo',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueGrey.shade800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.school,
                                    size: 16,
                                    color: Color(0xFF1E88E5), // Blue avatar
                                  ),
                                  label: const Text('Student Demo'),
                                  onPressed: _busy
                                      ? null
                                      : () => _quickLogin(AppConstants.roleStudent),
                                ),
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.person_pin,
                                    size: 16,
                                    color: Color(0xFF0F4C81),
                                  ),
                                  label: const Text('Teacher Demo'),
                                  onPressed: _busy
                                      ? null
                                      : () => _quickLogin(AppConstants.roleTeacher),
                                ),
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.admin_panel_settings,
                                    size: 16,
                                    color: Color(0xFFE65100),
                                  ),
                                  label: const Text('Admin Demo'),
                                  onPressed: _busy
                                      ? null
                                      : () => _quickLogin(AppConstants.roleAdmin),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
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
}
