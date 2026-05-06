import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../presentation/providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isEditing = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;
        if (user == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.account_circle, size: 100, color: Colors.grey),
                SizedBox(height: 20),
                Text('تسجيل الدخول',
                    style: GoogleFonts.cairo(
                        fontSize: 24, fontWeight: FontWeight.bold)),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Navigate to login
                  },
                  child: Text('تسجيل الدخول'),
                ),
              ],
            ),
          );
        }

        _fullNameController.text = user.fullName;
        _phoneController.text = user.phone;
        _emailController.text = user.email;

        return Scaffold(
          appBar: AppBar(
            title: Text('الملف الشخصي',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                icon: Icon(_isEditing ? Icons.save : Icons.edit),
                onPressed: _toggleEdit,
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              children: [
                // Profile Header
                Container(
                  padding: EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.primaryColor, AppTheme.accentColor],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 32),
                // Name
                _buildProfileField(
                  context,
                  Icons.person_outline,
                  'الاسم الكامل',
                  _fullNameController,
                  _isEditing,
                ),
                SizedBox(height: 24),
                // Phone
                _buildProfileField(
                  context,
                  Icons.phone_outlined,
                  'رقم الهاتف',
                  _phoneController,
                  _isEditing,
                ),
                SizedBox(height: 24),
                // Email
                _buildProfileField(
                  context,
                  Icons.email_outlined,
                  'البريد الإلكتروني',
                  _emailController,
                  _isEditing,
                ),
                SizedBox(height: 32),
                // Role
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.badge_outlined, color: AppTheme.primaryColor),
                      SizedBox(width: 16),
                      Text('الدور:',
                          style: GoogleFonts.cairo(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                      SizedBox(width: 16),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          user.role.toUpperCase(),
                          style: GoogleFonts.cairo(
                              fontSize: 14, color: AppTheme.primaryColor),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 48),
                // Buttons
                if (!_isEditing) ...[
                  ListTile(
                    leading: Icon(Icons.history, color: AppTheme.primaryColor),
                    title: Text('حجوزاتي'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // Navigate to bookings
                    },
                  ),
                  Divider(),
                  ListTile(
                    leading: Icon(Icons.favorite, color: AppTheme.primaryColor),
                    title: Text('المفضلة'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // Navigate to favorites
                    },
                  ),
                  Divider(),
                  ListTile(
                    leading:
                        Icon(Icons.notifications, color: AppTheme.primaryColor),
                    title: Text('الإشعارات'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // Navigate to notifications
                    },
                  ),
                ],
                Divider(),
                SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[400],
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25)),
                    ),
                    icon: Icon(Icons.logout, color: Colors.white),
                    label: Text(
                      'تسجيل الخروج',
                      style: GoogleFonts.cairo(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    onPressed: () {
                      Provider.of<AuthProvider>(context, listen: false)
                          .signOut();
                      Navigator.pop(context);
                    },
                  ),
                ),
                SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileField(
    BuildContext context,
    IconData icon,
    String label,
    TextEditingController controller,
    bool isEditing,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isEditing ? AppTheme.primaryColor : Colors.transparent),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600]),
          SizedBox(width: 16),
          Expanded(
            child: isEditing
                ? TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: label,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: GoogleFonts.cairo(fontSize: 16),
                    textDirection: TextDirection.rtl,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: GoogleFonts.cairo(
                              fontSize: 14, color: Colors.grey[600])),
                      Text(
                        controller.text.isEmpty ? label : controller.text,
                        style: GoogleFonts.cairo(
                            fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }
}
