import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  final SupabaseClient client = Supabase.instance.client;

  // Auth
  Future<UserModel?> signInWithEmail(String email, String password) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user != null) {
      final userData = await client
          .from('users')
          .select()
          .eq('id', response.user!.id)
          .single();
      return UserModel.fromJson(userData);
    }
    return null;
  }

  Future<UserModel?> signUp(
    String email,
    String password,
    String fullName,
    String phone,
  ) async {
    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
      );

      print('Supabase signUp response: ${response.user?.email}');
      if (response.user != null) {
        print('Trigger handles user insert...');

        // Wait for trigger + get user data
        await Future.delayed(Duration(milliseconds: 500));

        final userData = await client
            .from('users')
            .select()
            .eq('id', response.user!.id)
            .single();
        return UserModel.fromJson(userData);
      }
      print('SignUp failed');
      return null;
    } catch (e) {
      print('SignUp error: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  User? get currentUser => client.auth.currentUser;

  // Auth state changes handled in provider

  // Chalets

  Future<List<dynamic>> getChalets({
    String? city,
    double? minPrice,
    int? minBedrooms,
  }) async {
    print(
        '🔍 Supabase getChalets query params: city=$city, minPrice=$minPrice, minBedrooms=$minBedrooms');
    var query = client
        .from('chalets')
        .select('*, owner:users(full_name)') // Safe owner join
        .eq('is_available', true)
        .eq('is_approved', true);
    if (city != null) query = query.eq('location', city);
    if (minPrice != null) query = query.gte('price_per_night', minPrice);
    if (minBedrooms != null) query = query.gte('bedrooms', minBedrooms);

    final result = await query;
    print('📊 Chalets query result length: ${result.length}');
    return result;
  }

  Future<void> addChalet(Map<String, dynamic> chaletData) async {
    await client.from('chalets').insert(chaletData);
  }

  // Bookings
  Future<List<dynamic>> getBookings(String userId) async {
    return await client
        .from('bookings')
        .select('*, chalets(*)')
        .eq('guest_id', userId);
  }

  Future<void> createBooking(Map<String, dynamic> bookingData) async {
    await client.from('bookings').insert(bookingData);
  }

  // Reviews
  Future<List<dynamic>> getReviews(String chaletId) async {
    return await client
        .from('reviews')
        .select()
        .eq('chalet_id', chaletId)
        .order('created_at', ascending: false);
  }

  Future<void> addReview(Map<String, dynamic> reviewData) async {
    await client.from('reviews').insert(reviewData);
  }

  // Realtime Notifications
  Stream<List<dynamic>> getNotifications(String userId) async* {
    yield* client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false);
  }
}
