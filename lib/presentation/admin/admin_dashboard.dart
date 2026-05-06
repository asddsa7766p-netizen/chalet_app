import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'لوحة التحكم - أدمن',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
      ),
      body: const Center(
        child: Text(
          '🛡️ Admin Dashboard\n\nManage Chalets | Users | Bookings | Reports',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
