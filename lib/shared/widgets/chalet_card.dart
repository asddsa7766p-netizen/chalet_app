import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../data/models/chalet_model.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/helpers.dart';

class ChaletCard extends StatelessWidget {
  final ChaletModel chalet;
  final VoidCallback? onTap;

  const ChaletCard({
    super.key,
    required this.chalet,
    this.onTap,
  });

  Widget _buildImage() {
    if (chalet.images.isNotEmpty) {
      if (kIsWeb) {
        // Web fallback - Image.network
        return Image.network(
          chalet.images.first,
          height: 160,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            height: 160,
            color: Colors.grey[300],
            child: const Icon(Icons.image_not_supported,
                size: 50, color: Colors.grey),
          ),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              height: 160,
              color: Colors.grey[300],
              child: const Center(child: CircularProgressIndicator()),
            );
          },
        );
      } else {
        // Mobile - CachedNetworkImage
        return CachedNetworkImage(
          imageUrl: chalet.images.first,
          height: 160,
          width: double.infinity,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: Colors.grey[300],
            child: const Center(child: CircularProgressIndicator()),
          ),
          errorWidget: (context, url, error) => Container(
            height: 160,
            color: Colors.grey[300],
            child: const Icon(Icons.image_not_supported,
                size: 50, color: Colors.grey),
          ),
        );
      }
    }
    return Container(
      height: 160,
      color: Colors.grey[300],
      child: const Icon(Icons.hotel_outlined, size: 50, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              // Flexible height
              flex: 2,
              child: _buildImage(),
            ),
            Flexible(
              // Flexible content
              flex: 1,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            chalet.name,
                            style: GoogleFonts.cairo(
                              fontSize: 16, // Reduced from 18
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${CurrencyUtils.formatPrice(chalet.pricePerNight.toDouble())} /ليلة',
                          style: GoogleFonts.cairo(
                            fontSize: 14, // Reduced
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            chalet.location,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[600]),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        RatingBarIndicator(
                          rating: 4.5,
                          itemBuilder: (context, _) => const Icon(
                            Icons.star,
                            color: Colors.amber,
                          ),
                          itemCount: 5,
                          itemSize: 14,
                          unratedColor: Colors.amber.withAlpha(100),
                        ),
                        const SizedBox(width: 8),
                        Text('4.5 (23)',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[600])),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${chalet.bedrooms} غرف - ${chalet.bathrooms} حمامات - ${chalet.maxGuests} ضيف',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
