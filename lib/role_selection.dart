import 'package:flutter/material.dart';
import 'login.dart';

class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key});

  void _goToLogin(BuildContext context, String role) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LoginPage(role: role),
      ),
    );
  }

  Widget _buildRoleButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        height: 120,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Ingin masuk akun sebagai?",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),

                // Warga
                _buildRoleButton(
                  icon: Icons.people,
                  label: "Warga",
                  color: Colors.green,
                  onTap: () => _goToLogin(context, "warga"),
                ),
                const SizedBox(height: 20),

                // Staff
                _buildRoleButton(
                  icon: Icons.person,
                  label: "Staff",
                  color: Colors.green,
                  onTap: () => _goToLogin(context, "staff"),
                ),
                const SizedBox(height: 20),

                // RT/RW
                _buildRoleButton(
                  icon: Icons.account_circle,
                  label: "RT/RW",
                  color: Colors.green,
                  onTap: () => _goToLogin(context, "rtrw"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}