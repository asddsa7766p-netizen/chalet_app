import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite, size: 100, color: Colors.grey[400]),
            SizedBox(height: 24),
            Text(
              'المفضلة',
              style:
                  GoogleFonts.cairo(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text(
              'الشاليهات المفضلة ستظهر هنا',
              style: GoogleFonts.cairo(fontSize: 16, color: Colors.grey[600]),
            ),
            SizedBox(height: 48),
            ElevatedButton.icon(
              icon: Icon(Icons.search),
              label: Text('تصفح الشاليهات'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              onPressed: () {
                // Navigate to home
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
