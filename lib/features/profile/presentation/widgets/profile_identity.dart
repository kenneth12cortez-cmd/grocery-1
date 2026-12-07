import 'package:material_ui/material_ui.dart';

class ProfileIdentity extends StatelessWidget {
  final String initial;
  final String username;
  final String email;

  const ProfileIdentity({
    super.key,
    required this.initial,
    required this.username,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 58,
          backgroundColor: const Color(0xFF58B86B),
          child: Text(
            initial,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 45,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Username',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 3),
        Text(
          username,
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(email, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      ],
    );
  }
}
