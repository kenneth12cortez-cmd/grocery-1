import 'package:material_ui/material_ui.dart';

class UserAvatarBadge extends StatelessWidget {
  final String username;
  final double size;

  const UserAvatarBadge({
    super.key,
    required this.username,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedUsername = username.trim();
    final initial = trimmedUsername.isEmpty
        ? 'U'
        : trimmedUsername[0].toUpperCase();

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: const Color(0xFFE8F6EB),
      child: Text(
        initial,
        style: TextStyle(
          color: const Color(0xFF38A653),
          fontSize: size * 0.4375,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
