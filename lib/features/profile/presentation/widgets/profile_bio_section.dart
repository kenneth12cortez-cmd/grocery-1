import 'package:material_ui/material_ui.dart';

class ProfileBioSection extends StatelessWidget {
  final String bio;

  const ProfileBioSection({super.key, required this.bio});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'BIO',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          bio.isEmpty ? 'No bio yet. Tell people about yourself!' : bio,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: bio.isEmpty ? Colors.grey : Colors.black87,
          ),
        ),
      ],
    );
  }
}
