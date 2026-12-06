import 'package:material_ui/material_ui.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF9AE2AA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'FRESHLY',
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 3,
        ),
      ),
    );
  }
}
