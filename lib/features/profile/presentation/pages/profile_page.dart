import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/validators.dart';
import '../../data/profile_repository.dart';
import '../../logic/profile_controller.dart';
import '../widgets/profile_action_buttons.dart';
import '../widgets/profile_activity_section.dart';
import '../widgets/profile_bio_section.dart';
import '../widgets/profile_identity.dart';

class ProfilePage extends StatefulWidget {
  final ProfileRepository? profileRepository;

  const ProfilePage({super.key, this.profileRepository});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileController controller;

  @override
  void initState() {
    super.initState();
    controller = ProfileController(repository: widget.profileRepository);
    controller.loadProfile().then((_) {
      if (mounted) showMessage();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> editProfile() async {
    final usernameController = TextEditingController(text: controller.username);
    final bioController = TextEditingController(text: controller.bio);
    final formKey = GlobalKey<FormState>();
    final updatedProfile = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: usernameController,
                  validator: Validators.username,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: 'Enter your username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: bioController,
                  maxLength: 150,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Bio',
                    hintText: 'Tell people something about yourself...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(dialogContext, (
                usernameController.text.trim(),
                bioController.text.trim(),
              ));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    usernameController.dispose();
    bioController.dispose();

    if (updatedProfile == null || !mounted) return;
    await controller.updateProfile(
      newUsername: updatedProfile.$1,
      newBio: updatedProfile.$2,
    );
    if (mounted) showMessage();
  }

  Future<void> logout() async {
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
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Profile',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 20),
              ProfileIdentity(
                initial: controller.initial,
                username: controller.username,
                email: controller.email,
              ),
              const SizedBox(height: 25),
              ProfileEditButton(
                isSaving: controller.isSaving,
                onPressed: editProfile,
              ),
              const SizedBox(height: 25),
              ProfileBioSection(bio: controller.bio),
              const SizedBox(height: 30),
              const Divider(color: Color(0xFFEEEEEE)),
              const SizedBox(height: 15),
              const ProfileActivitySection(),
              const SizedBox(height: 35),
              const Divider(color: Color(0xFFEEEEEE)),
              const SizedBox(height: 20),
              ProfileLogoutButton(
                isLoading: controller.isLoggingOut,
                onPressed: logout,
              ),
              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}
