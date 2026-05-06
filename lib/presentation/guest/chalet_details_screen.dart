import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/helpers.dart';
import '../../../presentation/providers/auth_provider.dart';
import '../../../presentation/providers/chalet_provider.dart';
import '../../../data/models/chalet_model.dart';
import '../../../data/services/supabase_service.dart';
import '../../../shared/widgets/amenities_chip.dart';
import 'booking_screen.dart';

class ChaletDetailsScreen extends StatefulWidget {
  final String chaletId;
  const ChaletDetailsScreen({super.key, required this.chaletId});

  @override
  State<ChaletDetailsScreen> createState() => _ChaletDetailsScreenState();
}

class _ChaletDetailsScreenState extends State<ChaletDetailsScreen> {
  final SupabaseService _supabase = SupabaseService();
  ChaletModel? chalet;
  DateTime? checkIn;
  DateTime? checkOut;
  int guestCount = 2;
  String paymentMethod = 'cash';

  @override
  void initState() {
    super.initState();
    _loadChalet();
  }

  Future<void> _loadChalet() async {
    try {
      final chaletsProvider =
          Provider.of<ChaletProvider>(context, listen: false);
      chalet = chaletsProvider.chalets.firstWhere(
        (c) => c.id == widget.chaletId,
        orElse: () => ChaletModel(
          id: widget.chaletId,
          ownerId: '',
          owner: 'Demo Owner',
          name: 'شاليه الجبل الفاخر',
          description:
              'شاليه فاخر في قلب الطبيعة مع إطلالة خلابة على الجبال. يتسع لـ8 أشخاص، ويحتوي على جميع المرافق الحديثة.',
          location: AppConstants.palestinianCities[1],
          pricePerNight: 275.0,
          maxGuests: 8,
          bedrooms: 4,
          bathrooms: 3,
          amenities: AppConstants.amenityOptions.take(7).toList(),
          images: [
            'https://images.unsplash.com/photo-1571896349842-33c89424de2d?ixlib=rb-4.0.3&w=1200&q=80',
            'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?ixlib=rb-4.0.3&w=1200&q=80',
            'https://images.unsplash.com/photo-1578633290860-96ff1c0a7d24?ixlib=rb-4.0.3&w=1200&q=80',
            'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?ixlib=rb-4.0.3&w=1200&q=80',
            'https://images.unsplash.com/photo-1445019980597-93fa8acb246c?ixlib=rb-4.0.3&w=1200&q=80',
          ],
          isApproved: true,
          isAvailable: true,
          createdAt: DateTime.now(),
        ),
      );
      setState(() {});
    } catch (e) {
      debugPrint('Load chalet error: $e');
    }
  }

  double get totalPrice {
    if (checkIn == null || checkOut == null) return 0;
    final nights = checkOut!.difference(checkIn!).inDays;
    return nights * chalet!.pricePerNight;
  }

  @override
  Widget build(BuildContext context) {
    if (chalet == null) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            floating: true,
            pinned: true,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CarouselSlider(
                    options: CarouselOptions(
                      height: 320,
                      viewportFraction: 1.0,
                      enableInfiniteScroll: true,
                    ),
                    items: chalet!.images
                        .map((url) => CachedNetworkImage(
                              imageUrl: url,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(color: Colors.white),
                              ),
                              errorWidget: (context, url, error) =>
                                  Icon(Icons.hotel, size: 100),
                            ))
                        .toList(),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.0, 0.4],
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            leading: Padding(
              padding: EdgeInsets.all(12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.arrow_back_ios_new,
                      color: Colors.white, size: 18),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title & Rating
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            chalet!.name,
                            style: GoogleFonts.cairo(
                                fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                        ),
                        RatingBarIndicator(
                          rating: 4.8,
                          itemBuilder: (context, _) =>
                              Icon(Icons.star, color: Colors.amber),
                          itemCount: 5,
                          itemSize: 24,
                          unratedColor: Colors.amber.withOpacity(0.3),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    // Location & Price
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            color: Colors.grey[700], size: 20),
                        SizedBox(width: 8),
                        Expanded(
                            child: Text(chalet!.location,
                                style: GoogleFonts.cairo(fontSize: 16))),
                        Text(
                          '${chalet!.pricePerNight.toStringAsFixed(0)} د.ن /ليلة',
                          style: GoogleFonts.cairo(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    // Details Row
                    Row(
                      children: [
                        Expanded(
                            child: _buildDetailChip(
                                Icons.bed, '${chalet!.bedrooms} غرف')),
                        SizedBox(width: 12),
                        Expanded(
                            child: _buildDetailChip(
                                Icons.bathtub, '${chalet!.bathrooms} حمام')),
                      ],
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                            child: _buildDetailChip(
                                Icons.people, '${chalet!.maxGuests} ضيف')),
                        SizedBox(width: 12),
                        Expanded(
                            child: _buildDetailChip(Icons.verified, 'مُعتمد')),
                      ],
                    ),
                    SizedBox(height: 32),
                    Text('الوصف',
                        style: GoogleFonts.cairo(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 16),
                    Text(chalet!.description,
                        style: GoogleFonts.cairo(fontSize: 16, height: 1.6)),
                    SizedBox(height: 32),
                    Row(
                      children: [
                        Icon(Icons.local_offer_outlined,
                            color: AppTheme.primaryColor, size: 28),
                        SizedBox(width: 12),
                        Text('المرافق',
                            style: GoogleFonts.cairo(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: chalet!.amenities
                          .take(10)
                          .map((amenity) => AmenitiesChip(label: amenity))
                          .toList(),
                    ),
                    SizedBox(height: 32),
                    Row(
                      children: [
                        Icon(Icons.calendar_today,
                            color: AppTheme.primaryColor, size: 28),
                        SizedBox(width: 12),
                        Text('حدد التواريخ',
                            style: GoogleFonts.cairo(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TableCalendar(
                        firstDay: DateTime.now(),
                        lastDay: DateTime.now().add(Duration(days: 365)),
                        focusedDay: DateTime.now(),
                        rangeStartDay: checkIn,
                        rangeEndDay: checkOut,
                        rangeSelectionMode: RangeSelectionMode.toggledOn,
                        onRangeSelected: (rangeStart, rangeEnd, focusedDay) {
                          setState(() {
                            checkIn = rangeStart;
                            checkOut = rangeEnd;
                          });
                        },
                        calendarStyle: CalendarStyle(
                          selectedDecoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          rangeHighlightColor:
                              AppTheme.primaryColor.withOpacity(0.3),
                          todayDecoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                        ),
                        headerStyle: HeaderStyle(
                          titleCentered: true,
                          formatButtonVisible: false,
                          titleTextStyle: GoogleFonts.cairo(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    if (checkIn != null && checkOut != null) ...[
                      SizedBox(height: 32),
                      // Guest count & total
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.green[50]!, Colors.green[100]!],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: Colors.green.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('الليلة',
                                    style: GoogleFonts.cairo(
                                        fontSize: 16, color: Colors.grey[700])),
                                Text(
                                    '${chalet!.pricePerNight.toStringAsFixed(0)} د.ن',
                                    style: GoogleFonts.cairo(fontSize: 16)),
                              ],
                            ),
                            SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                    '${checkOut!.difference(checkIn!).inDays} ليالي',
                                    style: GoogleFonts.cairo(
                                        fontSize: 16, color: Colors.grey[700])),
                                Text(
                                    '${checkOut!.difference(checkIn!).inDays} ليلة',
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
                                  '${totalPrice.toStringAsFixed(0)} د.ن',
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
                      SizedBox(height: 32),
                      // Book Button
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 12,
                          ),
                          onPressed: () {
                            final authProvider = Provider.of<AuthProvider>(
                                context,
                                listen: false);
                            if (authProvider.user != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BookingScreen(
                                    chalet: chalet!,
                                    checkIn: checkIn!,
                                    checkOut: checkOut!,
                                    totalPrice: totalPrice,
                                  ),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('يرجى تسجيل الدخول')),
                              );
                            }
                          },
                          child: Text(
                            'احجز الآن - ${totalPrice.toStringAsFixed(0)} د.ن',
                            style: GoogleFonts.cairo(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailChip(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 22),
          SizedBox(width: 8),
          Text(text,
              style:
                  GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
