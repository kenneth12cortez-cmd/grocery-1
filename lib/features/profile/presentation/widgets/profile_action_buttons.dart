import 'package:material_ui/material_ui.dart';

class ProfileEditButton extends StatelessWidget {
  final bool isSaving;
  final VoidCallback onPressed;

  const ProfileEditButton({
    super.key,
    required this.isSaving,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 45,
      child: OutlinedButton(
        onPressed: isSaving ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          side: const BorderSide(color: Color(0xFFDDDDDD)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: isSaving
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text(
                'Edit Profile',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
      ),
    );
  }
}

class ProfileLogoutButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const ProfileLogoutButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.logout),
        label: Text(isLoading ? 'Logging Out' : 'Log Out'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFEEEE),
          foregroundColor: Colors.red,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
