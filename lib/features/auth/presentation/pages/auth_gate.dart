import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/validators.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../../../profile/data/profile_repository.dart';
import '../../data/auth_repository.dart';
import '../../logic/auth_state_controller.dart';
import 'login_page.dart';

class AuthGate extends StatefulWidget {
  final AuthRepository? authRepository;
  final ProfileRepository? profileRepository;
  final WidgetBuilder? dashboardBuilder;

  const AuthGate({
    super.key,
    this.authRepository,
    this.profileRepository,
    this.dashboardBuilder,
  });

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthStateController _controller;
  bool _recoveryDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AuthStateController(repository: widget.authRepository)
      ..addListener(_handleAuthState);
  }

  void _handleAuthState() {
    if (!_controller.isPasswordRecoveryPending ||
        _recoveryDialogOpen ||
        !mounted) {
      return;
    }
    _recoveryDialogOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _PasswordRecoveryDialog(
          onSave: _controller.updatePassword,
          errorMessage: () => _controller.message,
        ),
      );
      _recoveryDialogOpen = false;
    });
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleAuthState)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) => _controller.isAuthenticated
          ? widget.dashboardBuilder?.call(context) ?? const DashboardPage()
          : LoginPage(
              authRepository: widget.authRepository,
              profileRepository: widget.profileRepository,
            ),
    );
  }
}

class _PasswordRecoveryDialog extends StatefulWidget {
  final Future<bool> Function({
    required String password,
    required String confirmPassword,
  })
  onSave;
  final String? Function() errorMessage;

  const _PasswordRecoveryDialog({
    required this.onSave,
    required this.errorMessage,
  });

  @override
  State<_PasswordRecoveryDialog> createState() =>
      _PasswordRecoveryDialogState();
}

class _PasswordRecoveryDialogState extends State<_PasswordRecoveryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final success = await widget.onSave(
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
    );
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      if (!success) {
        _errorMessage =
            widget.errorMessage() ??
            'Could not update your password. Try again.';
      }
    });
    if (success) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Choose a new password'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                validator: Validators.password,
                decoration: InputDecoration(
                  labelText: 'New password',
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmation,
                validator: (value) =>
                    Validators.confirmPassword(value, _passwordController.text),
                decoration: InputDecoration(
                  labelText: 'Confirm new password',
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                      () => _obscureConfirmation = !_obscureConfirmation,
                    ),
                    icon: Icon(
                      _obscureConfirmation
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save password'),
        ),
      ],
    );
  }
}
