import 'package:material_ui/material_ui.dart';

class DashboardHeader extends StatelessWidget {
  final String brandName;
  final VoidCallback onProfileTap;

  const DashboardHeader({
    super.key,
    required this.brandName,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          brandName,
          style: const TextStyle(
            color: Color(0xFF58B86B),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        GestureDetector(
          onTap: onProfileTap,
          child: const CircleAvatar(
            radius: 22,
            backgroundColor: Color(0xFF58B86B),
            child: Icon(Icons.person, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
