import 'package:material_ui/material_ui.dart';

class ProfileActivitySection extends StatelessWidget {
  const ProfileActivitySection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Row(
          children: [
            Icon(Icons.grid_on, size: 22),
            SizedBox(width: 10),
            Text(
              'My Grocery lists',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        SizedBox(height: 25),
        Icon(Icons.eco_outlined, size: 45, color: Color(0xFF79CE8D)),
        SizedBox(height: 10),
        Text(
          'Nothing here yet',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 5),
        Text('Lists here.', style: TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }
}
