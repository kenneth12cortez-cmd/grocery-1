import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/validators.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../dashboard/data/dashboard_repository.dart';
import '../../data/profile_repository.dart';
import '../../logic/profile_controller.dart';
import '../widgets/profile_action_buttons.dart';
import '../widgets/profile_activity_section.dart';
import '../widgets/profile_identity.dart';

class ProfilePage extends StatefulWidget {
  final ProfileRepository? profileRepository;
  final DashboardDataRepository? dashboardRepository;
  final AuthRepository? authRepository;

  const ProfilePage({
    super.key,
    this.profileRepository,
    this.dashboardRepository,
    this.authRepository,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileController controller;

  @override
  void initState() {
    super.initState();
    controller = ProfileController(
      repository: widget.profileRepository,
      dashboardRepository: widget.dashboardRepository,
      authRepository: widget.authRepository,
    );
    controller.loadProfile().then((_) {
      if (mounted) showMessage();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> editUsername() async {
    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _UsernameEditorSheet(
        initialUsername: controller.username,
        onSave: (username) => controller.updateProfile(newUsername: username),
        errorMessage: () => controller.message,
      ),
    );
    if (updated == true && mounted) showMessage();
  }

  Future<void> changePassword() async {
    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _PasswordEditorSheet(
        onSave: controller.updatePassword,
        errorMessage: () => controller.message,
      ),
    );
    if (updated == true && mounted) showMessage();
  }

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to continue.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = await controller.logout();
    if (!mounted) return;

    if (success) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      showMessage();
    }
  }

  void showMessage() {
    final message = controller.message;
    if (message == null) return;
    controller.clearMessage();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Profile',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfileIdentity(
                username: controller.username,
                email: controller.email,
                isSaving: controller.isSaving,
                onEdit: editUsername,
              ),
              const SizedBox(height: 16),
              ProfileActivitySection(
                productCount: controller.activityData?.productCount,
                storeCount: controller.activityData?.storeCount,
                priceEntryCount: controller.activityData?.priceLogCount,
              ),
              const SizedBox(height: 24),
              const Text(
                'Account & Preferences',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _AccountPreferencesCard(
                onEditUsername: editUsername,
                onChangePassword: changePassword,
              ),
              const SizedBox(height: 24),
              ProfileLogoutButton(
                isLoading: controller.isLoggingOut,
                onPressed: logout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountPreferencesCard extends StatelessWidget {
  final VoidCallback onEditUsername;
  final VoidCallback onChangePassword;

  const _AccountPreferencesCard({
    required this.onEditUsername,
    required this.onChangePassword,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline, color: Color(0xFF38A653)),
            title: const Text('Edit Username'),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: onEditUsername,
          ),
          const Divider(height: 1, indent: 56, color: Color(0xFFEEEEEE)),
          ListTile(
            leading: const Icon(Icons.lock_outline, color: Color(0xFF38A653)),
            title: const Text('Change Password'),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: onChangePassword,
          ),
          const Divider(height: 1, indent: 56, color: Color(0xFFEEEEEE)),
          const ListTile(
            leading: Icon(Icons.straighten_outlined, color: Color(0xFF38A653)),
            title: Text('Unit & Currency Standards'),
            subtitle: Text(
              'Currency: PHP (₱)\nStandard Units: 100g / 100ml / 1 pc',
            ),
            isThreeLine: true,
          ),
        ],
      ),
    );
  }
}

class _UsernameEditorSheet extends StatefulWidget {
  final String initialUsername;
  final Future<bool> Function(String username) onSave;
  final String? Function() errorMessage;

  const _UsernameEditorSheet({
    required this.initialUsername,
    required this.onSave,
    required this.errorMessage,
  });

  @override
  State<_UsernameEditorSheet> createState() => _UsernameEditorSheetState();
}

class _UsernameEditorSheetState extends State<_UsernameEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController = TextEditingController(
    text: widget.initialUsername,
  );
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final saved = await widget.onSave(_usernameController.text.trim());
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _isSaving = false;
        _errorMessage = widget.errorMessage() ?? 'Could not update username.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Edit Username',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _usernameController,
                  autofocus: true,
                  validator: Validators.username,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: 16),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  overflowAlignment: OverflowBarAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save Username'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PasswordEditorSheet extends StatefulWidget {
  final Future<bool> Function({
    required String newPassword,
    required String confirmPassword,
  })
  onSave;
  final String? Function() errorMessage;

  const _PasswordEditorSheet({
    required this.onSave,
    required this.errorMessage,
  });

  @override
  State<_PasswordEditorSheet> createState() => _PasswordEditorSheetState();
}

class _PasswordEditorSheetState extends State<_PasswordEditorSheet> {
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
    final saved = await widget.onSave(
      newPassword: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
    );
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _isSaving = false;
        _errorMessage = widget.errorMessage() ?? 'Could not update password.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Change Password',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _passwordController,
                  autofocus: true,
                  obscureText: _obscurePassword,
                  validator: Validators.password,
                  decoration: InputDecoration(
                    labelText: 'New Password',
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
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmation,
                  validator: (value) => Validators.confirmPassword(
                    value,
                    _passwordController.text,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Confirm New Password',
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
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: 16),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  overflowAlignment: OverflowBarAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save Password'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
