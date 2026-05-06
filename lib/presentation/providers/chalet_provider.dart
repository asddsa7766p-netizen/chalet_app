import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/chalet_model.dart';
import '../../data/services/supabase_service.dart';
import '../../data/models/user_model.dart' as app_models;

/// Provider لواجهة الشاليهات + ربط ميزة المفضلة (favorites) مع Supabase.
class ChaletProvider extends ChangeNotifier {
  final SupabaseService _supabase = SupabaseService();

  List<ChaletModel> _chalets = [];
  List<ChaletModel> _filteredChalets = [];
  bool _isLoading = false;
  String? _error;
  String? _selectedCity;
  double? _minPrice;
  int? _minBedrooms;

  /// IDs الشاليهات المفضلة للمستخدم الحالي.
  ///
  /// ملاحظة: في جدول favorites لديك chalet_id نوعه int8.
  /// لهذا نخزنها كـ String داخل التطبيق لتسهيل المقارنة.
  final List<String> _favoriteIds = [];

  List<ChaletModel> get chalets => _chalets;
  List<ChaletModel> get filteredChalets => _filteredChalets;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;

  String? get selectedCity => _selectedCity;

  /// قائمة IDs المفضلة.
  List<String> get favoriteIds => List.unmodifiable(_favoriteIds);

  bool isFavorite(String chaletId) => _favoriteIds.contains(chaletId);

  Future<void> fetchChalets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // قد تكون هناك Seed data / Dummy setup في قاعدة البيانات.
      final data = await _supabase.getChalets();

      if (data.isEmpty) {
        _chalets = [];
      } else {
        _chalets = data.map((json) => ChaletModel.fromJson(json)).toList();
      }

      _filteredChalets = List.from(_chalets);
    } catch (e) {
      _error = 'خطأ في تحميل الشاليهات: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFavorites() async {
    try {
      _favoriteIds.clear();
      notifyListeners();

      final client = _supabase.client;
      final user = client.auth.currentUser;
      if (user == null) {
        // لا يوجد مستخدم => لا مفضلة
        return;
      }

      // favorites: (id int8, user_id uuid, chalet_id int8)
      final data = await client
          .from('favorites')
          .select('chalet_id')
          .eq('user_id', user.id);

      final ids = (data as List<dynamic>)
          .map((row) => row['chalet_id'].toString())
          .toList();

      _favoriteIds
        ..clear()
        ..addAll(ids);

      notifyListeners();
    } catch (e) {
      // في حال error لا نكسر الواجهة
      _error = 'خطأ في تحميل المفضلة: $e';
      notifyListeners();
    }
  }

  /// يقوم بإضافة/حذف المفضلة للمستخدم.
  /// chaletId هنا يأتي غالباً من UI كـ String.
  Future<void> toggleFavorite(String chaletId) async {
    final client = _supabase.client;
    final user = client.auth.currentUser;

    if (user == null) {
      // مطلوب تسجيل دخول قبل أي تعديل
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    final chaletIdInt = int.tryParse(chaletId);
    if (chaletIdInt == null) {
      throw Exception('chaletId غير صالح: $chaletId');
    }

    try {
      // تأكد إن كان موجوداً قبل الحذف/الإضافة
      final existsResult = await client
          .from('favorites')
          .select('id')
          .eq('user_id', user.id)
          .eq('chalet_id', chaletIdInt)
          .maybeSingle();

      final exists = existsResult != null;

      if (exists) {
        await client
            .from('favorites')
            .delete()
            .eq('user_id', user.id)
            .eq('chalet_id', chaletIdInt);

        _favoriteIds.remove(chaletId);
      } else {
        await client.from('favorites').insert({
          'user_id': user.id,
          'chalet_id': chaletIdInt,
        });

        if (!_favoriteIds.contains(chaletId)) {
          _favoriteIds.add(chaletId);
        }
      }

      notifyListeners();
    } catch (e) {
      _error = 'خطأ في تحديث المفضلة: $e';
      notifyListeners();
      rethrow;
    }
  }

  void filterChalets({
    String? city,
    double? minPrice,
    int? minBedrooms,
  }) {
    _selectedCity = city;
    _minPrice = minPrice;
    _minBedrooms = minBedrooms;

    _filteredChalets = _chalets.where((chalet) {
      if (city != null && chalet.location != city) return false;
      if (minPrice != null && chalet.pricePerNight < minPrice) return false;
      if (minBedrooms != null && chalet.bedrooms < minBedrooms) return false;
      return true;
    }).toList();

    notifyListeners();
  }

  void clearFilters() {
    _selectedCity = null;
    _minPrice = null;
    _minBedrooms = null;
    _filteredChalets = List.from(_chalets);
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> createChalet(Map<String, dynamic> data) async {
    try {
      await _supabase.addChalet(data);
      await fetchChalets();
    } catch (e) {
      _error = 'خطأ في إضافة الشاليه: $e';
      notifyListeners();
    }
  }
}
