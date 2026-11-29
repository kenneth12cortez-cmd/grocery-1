<<<<<<< HEAD

import 'package:flutter/material.dart';
import 'profile_page.dart';
=======
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'login_page.dart';
>>>>>>> origin/dev

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  // Profile button
  void openProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfilePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
<<<<<<< HEAD
            // Profile button
            Positioned(
              top: 15,
              right: 20,
              child: GestureDetector(
              onTap: () => openProfile(context),
              child: const CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xFF58B86B),
                child: Icon(
                  Icons.person,
                  color: Colors.white,
=======
            const Icon(
              Icons.check_circle_outline,
              size: 80,
              color: Color(0xFF79CE8D),
            ),
            const SizedBox(height: 20),
            const Text(
              'You\'re logged in!',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Login was successful.',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 15),
            Text(
              user?.email ?? 'No email found',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton(
                onPressed: () => logout(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF79CE8D),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
>>>>>>> origin/dev
                ),
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
