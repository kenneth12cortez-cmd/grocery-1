import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/validators.dart';
import '../../data/auth_repository.dart';
import '../../logic/auth_controller.dart';
import '../../../profile/data/profile_repository.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_text_field.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  final AuthRepository? authRepository;
  final ProfileRepository? profileRepository;

  const LoginPage({super.key, this.authRepository, this.profileRepository});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final AuthController controller;
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = AuthController(
      repository: widget.authRepository,
      profileRepository: widget.profileRepository,
    );
  }

  Future<void> login() async {
    debugPrint('[Login] button tapped');
    final formIsValid = _formKey.currentState?.validate() ?? false;
    debugPrint('[Login] form valid: $formIsValid');
    if (!formIsValid) return;

    final success = await controller.login(
      email: emailController.text,
      password: passwordController.text,
    );
    if (!mounted) return;

    if (!success) showMessage();
  }

  Future<void> showForgotPasswordDialog() async {
    final resetEmailController = TextEditingController(
      text: emailController.text.trim(),
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _ForgotPasswordDialog(
        emailController: resetEmailController,
        onSubmit: controller.requestPasswordReset,
        errorMessage: () => controller.message,
      ),
    );
    resetEmailController.dispose();
  }

  void showMessage() {
    final message = controller.message;
    if (message == null) return;
    controller.clearMessage();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    controller.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthHeader(),

                  const SizedBox(height: 30),

                  const Text(
                    'Login',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 25),

                  // Email input
                  AuthTextField(
                    controller: emailController,
                    hintText: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Please enter your email.'
                        : null,
                  ),

                  const SizedBox(height: 15),

                  // Password input
                  AuthTextField(
                    controller: passwordController,
                    hintText: 'Password',
                    obscureText: true,
                    showVisibilityToggle: true,
                    validator: (value) => value == null || value.isEmpty
                        ? 'Please enter your password.'
                        : null,
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: controller.isLoading
                          ? null
                          : showForgotPasswordDialog,
                      child: const Text('Forgot Password?'),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Login button
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: controller.isLoading ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: controller.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Login', style: TextStyle(fontSize: 16)),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Register navigation
                  TextButton(
                    onPressed: controller.isLoading
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegisterPage(),
                              ),
                            );
                          },
                    child: const Text(
                      'Don\'t have an account? Register',
                      style: TextStyle(color: Color(0xFF059669)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  final TextEditingController emailController;
  final Future<bool> Function(String email) onSubmit;
  final String? Function() errorMessage;

  const _ForgotPasswordDialog({
    required this.emailController,
    required this.onSubmit,
    required this.errorMessage,
  });

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  bool _isConfirmed = false;
  String? _errorMessage;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final sent = await widget.onSubmit(widget.emailController.text);
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _isConfirmed = sent;
      _errorMessage = sent
          ? null
          : widget.errorMessage() ??
                'Could not send the reset email. Try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reset password'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Enter your email and we will send a reset link.'),
              const SizedBox(height: 16),
              TextFormField(
                controller: widget.emailController,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
              ],
              if (_isConfirmed) ...[
                const SizedBox(height: 12),
                const Text(
                  'If an account exists for this email, a password reset link has been sent.',
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        if (!_isConfirmed)
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Send reset link'),
          ),
      ],
    );
  }
}
