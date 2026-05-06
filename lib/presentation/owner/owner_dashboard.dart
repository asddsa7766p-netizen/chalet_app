import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'لوحة التحكم - صاحب شاليه',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
      ),
      body: const Center(
        child: Text(
          '🏠 Owner Dashboard\n\nMy Chalets | Bookings | Earnings | Profile',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.house), label: 'شاليهاتي'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'الأرباح'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'الحساب'),
        ],
      ),
    );
  }
}
