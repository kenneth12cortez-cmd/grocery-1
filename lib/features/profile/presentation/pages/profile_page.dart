import 'package:material_ui/material_ui.dart';

import '../../../auth/presentation/pages/login_page.dart';
import '../../logic/profile_controller.dart';
import '../widgets/profile_action_buttons.dart';
import '../widgets/profile_activity_section.dart';
import '../widgets/profile_bio_section.dart';
import '../widgets/profile_identity.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileController controller;

  @override
  void initState() {
    super.initState();
    controller = ProfileController();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> editBio() async {
    final textController = TextEditingController(text: controller.bio);
    final newBio = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Bio'),
        content: TextField(
          controller: textController,
          maxLength: 150,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Tell people something about yourself...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, textController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textController.dispose();

    if (newBio == null || !mounted) return;
    await controller.updateBio(newBio);
    if (mounted) showMessage();
  }

  Future<void> logout() async {
    final success = await controller.logout();
    if (!mounted) return;

    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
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
                onPressed: editBio,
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
