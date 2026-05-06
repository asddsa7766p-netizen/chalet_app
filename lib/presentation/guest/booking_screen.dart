import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../presentation/providers/auth_provider.dart';
import '../../../data/services/supabase_service.dart';
import '../../../data/models/chalet_model.dart';

class BookingScreen extends StatefulWidget {
  final ChaletModel chalet;
  final DateTime checkIn;
  final DateTime checkOut;
  final double totalPrice;
  final int guestCount;
  final String paymentMethod;

  const BookingScreen({
    super.key,
    required this.chalet,
    required this.checkIn,
    required this.checkOut,
    required this.totalPrice,
    this.guestCount = 2,
    this.paymentMethod = 'cash',
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final SupabaseService _supabase = SupabaseService();

  Future<void> _confirmBooking() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('يرجى تسجيل الدخول')),
      );
      return;
    }

    try {
      final bookingData = {
        'chalet_id': widget.chalet.id,
        'guest_id': user.id,
        'check_in': widget.checkIn.toIso8601String().split('T')[0],
        'check_out': widget.checkOut.toIso8601String().split('T')[0],
        'total_price': widget.totalPrice,
        'status': 'pending',
        'payment_method': widget.paymentMethod,
        'guest_count': widget.guestCount,
      };

      await _supabase.createBooking(bookingData);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم إرسال طلب الحجز بنجاح! سيتم التواصل معك قريباً.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في الحجز: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalNights = widget.checkOut.difference(widget.checkIn).inDays;

    return Scaffold(
      appBar: AppBar(
        title: Text('تأكيد الحجز',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryColor,
        elevation: 1,
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chalet Info
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CachedNetworkImage(
                      imageUrl: widget.chalet.images.isNotEmpty
                          ? widget.chalet.images.first
                          : '',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          Container(color: Colors.grey[200]),
                      errorWidget: (context, url, error) =>
                          Icon(Icons.hotel, size: 40),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.chalet.name,
                          style: GoogleFonts.cairo(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(widget.chalet.location,
                            style: GoogleFonts.cairo(color: Colors.grey[700])),
                        Text(
                          '${widget.chalet.pricePerNight} د.ن / ليلة',
                          style: GoogleFonts.cairo(
                              fontSize: 16,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 32),
            // Dates
            _buildSection(
                'التواريخ',
                Column(
                  children: [
                    _buildDateRow(Icons.calendar_today_outlined, 'الوصول',
                        widget.checkIn),
                    _buildDateRow(Icons.calendar_today_outlined, 'المغادرة',
                        widget.checkOut),
                    Text('${totalNights} ليلة',
                        style: GoogleFonts.cairo(fontSize: 16)),
                  ],
                )),
            SizedBox(height: 24),
            // Guests
            _buildSection(
                'الضيوف',
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${widget.guestCount} ضيف',
                          style: GoogleFonts.cairo(
                              fontSize: 18, fontWeight: FontWeight.w600)),
                      Row(
                        children: [
                          Text('السعة القصوى: ${widget.chalet.maxGuests}',
                              style: GoogleFonts.cairo(
                                  fontSize: 14, color: Colors.grey[600])),
                        ],
                      ),
                    ],
                  ),
                )),
            SizedBox(height: 24),
            // Payment
            _buildSection(
                'طريقة الدفع',
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          'الدفع: ${widget.paymentMethod == "cash" ? "كاش عند الاستلام" : "بطاقة ائتمان"}',
                          style: GoogleFonts.cairo(
                              fontSize: 18, fontWeight: FontWeight.w600)),
                      Icon(Icons.payment, color: Colors.green[600]),
                    ],
                  ),
                )),
            SizedBox(height: 32),
            // Price Summary
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.withValues(alpha: 0.4)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('السعر للليلة الواحدة',
                          style: GoogleFonts.cairo(
                              fontSize: 16, color: Colors.grey[700])),
                      Text('${widget.chalet.pricePerNight} د.ن',
                          style: GoogleFonts.cairo(fontSize: 16)),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('عدد الليالي',
                          style: GoogleFonts.cairo(
                              fontSize: 16, color: Colors.grey[700])),
                      Text('$totalNights ليلة',
                          style: GoogleFonts.cairo(fontSize: 16)),
                    ],
                  ),
                  Divider(),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('الإجمالي',
                          style: GoogleFonts.cairo(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[800])),
                      Text(
                        '${widget.totalPrice} د.ن',
                        style: GoogleFonts.cairo(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[800]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Spacer(),
            // Confirm Button
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                  elevation: 8,
                ),
                onPressed: _confirmBooking,
                child: Text(
                  'تأكيد الحجز - ${widget.totalPrice} د.ن',
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style:
                GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 16),
        child,
      ],
    );
  }

  Widget _buildDateRow(IconData icon, String label, DateTime date) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
          SizedBox(width: 12),
          Text(label, style: GoogleFonts.cairo(fontSize: 16)),
          SizedBox(width: 16),
          Text(
            '${date.day} ${[
              'يناير',
              'فبراير',
              'مارس',
              'أبريل',
              'مايو',
              'يونيو',
              'يوليو',
              'أغسطس',
              'سبتمبر',
              'أكتوبر',
              'نوفمبر',
              'ديسمبر'
            ][date.month - 1]} ${date.year}',
            style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
