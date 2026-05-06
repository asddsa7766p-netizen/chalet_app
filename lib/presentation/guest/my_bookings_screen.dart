import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../presentation/providers/auth_provider.dart';
import '../../../data/services/supabase_service.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final SupabaseService _supabase = SupabaseService();

  Future<void> _cancelBooking(String bookingId) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;

    if (user == null) return;

    try {
      await _supabase.client
          .from('bookings')
          .update({'status': 'cancelled'}).eq('id', bookingId);
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('تم إلغاء الحجز بنجاح'),
            backgroundColor: Colors.orange),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('خطأ في الإلغاء: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    if (user == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('تسجيل الدخول لرؤية حجوزاتك',
                style: GoogleFonts.cairo(fontSize: 18)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => Future.delayed(Duration(seconds: 1)),
      child: FutureBuilder<List>(
        future: _supabase.client
            .from('bookings')
            .select('*, chalets(*)')
            .eq('guest_id', user.id)
            .order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final bookings = snapshot.data ?? [];

          if (bookings.isEmpty) {
            return ListView(
              children: [
                SizedBox(height: 100),
                Icon(Icons.event_busy, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text('لا توجد حجوزات حالياً',
                    style: GoogleFonts.cairo(fontSize: 18)),
                Text('احجز شاليه الآن!',
                    style: GoogleFonts.cairo(fontSize: 14, color: Colors.grey)),
              ],
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              final chalet = booking['chalets'] ?? {};
              final status = booking['status'] ?? 'pending';
              final checkIn = DateTime.parse(booking['check_in'] ?? '');
              final checkOut = DateTime.parse(booking['check_out'] ?? '');

              Color statusColor;
              IconData statusIcon;
              String statusText;
              switch (status) {
                case 'pending':
                  statusColor = Colors.orange;
                  statusIcon = Icons.hourglass_empty;
                  statusText = 'قيد الانتظار';
                  break;
                case 'confirmed':
                  statusColor = Colors.green;
                  statusIcon = Icons.check_circle;
                  statusText = 'مؤكد';
                  break;
                case 'cancelled':
                  statusColor = Colors.red;
                  statusIcon = Icons.cancel;
                  statusText = 'ملغي';
                  break;
                case 'completed':
                  statusColor = Colors.blue;
                  statusIcon = Icons.verified;
                  statusText = 'مكتمل';
                  break;
                default:
                  statusColor = Colors.grey;
                  statusIcon = Icons.help;
                  statusText = status;
              }

              return Card(
                margin: EdgeInsets.only(bottom: 16),
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Chalet Name
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child:
                                Icon(Icons.hotel, color: AppTheme.primaryColor),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  chalet['name'] ?? 'شاليه',
                                  style: GoogleFonts.cairo(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(chalet['location'] ?? '',
                                    style: GoogleFonts.cairo(
                                        color: Colors.grey[600])),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon, color: statusColor, size: 16),
                                SizedBox(width: 4),
                                Text(statusText,
                                    style: GoogleFonts.cairo(
                                        color: statusColor,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      // Dates
                      Row(
                        children: [
                          Icon(Icons.calendar_today, color: Colors.grey[600]),
                          SizedBox(width: 12),
                          Expanded(
                              child: Text(
                                  'الوصول: ${checkIn.day}/${checkIn.month}/${checkIn.year}')),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, color: Colors.grey[600]),
                          SizedBox(width: 12),
                          Expanded(
                              child: Text(
                                  'المغادرة: ${checkOut.day}/${checkOut.month}/${checkOut.year}')),
                        ],
                      ),
                      SizedBox(height: 20),
                      // Price
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('الإجمالي:',
                              style: GoogleFonts.cairo(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(
                            '${booking['total_price'] ?? 0} د.ن',
                            style: GoogleFonts.cairo(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      if (status == 'pending') ...[
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red[400],
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20)),
                                ),
                                onPressed: () => _cancelBooking(booking['id']),
                                icon: Icon(Icons.cancel, color: Colors.white),
                                label: Text('إلغاء الحجز',
                                    style: GoogleFonts.cairo(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
