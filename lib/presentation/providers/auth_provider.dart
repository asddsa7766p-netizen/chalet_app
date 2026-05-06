import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthChangeEvent;
import '../../data/services/supabase_service.dart';
import '../../data/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseService _supabase = SupabaseService();
  UserModel? _user;
  bool _isLoading = true;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  bool get isGuest => _user?.role == 'guest';
  bool get isOwner => _user?.role == 'owner';
  bool get isAdmin => _user?.role == 'admin';

  AuthProvider() {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _supabase.client.auth.onAuthStateChange.listen((data) async {
      if (data.event == AuthChangeEvent.signedIn) {
        _isLoading = true;
        notifyListeners();
        final userData = await _supabase.client
            .from('users')
            .select()
            .eq('id', data.session!.user.id)
            .single();
        _user = UserModel.fromJson(userData);
      } else if (data.event == AuthChangeEvent.signedOut) {
        _user = null;
      }
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<bool> signIn(String email, String password) async {
    try {
      print('AuthProvider signIn called with: $email');
      _isLoading = true;
      notifyListeners();
      final user = await _supabase.signInWithEmail(email, password);
      print('signIn result: ${user != null}');
      if (user != null) {
        _user = user;
      }
      _isLoading = false;
      notifyListeners();
      return user != null;
    } catch (e) {
      print('signIn error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp(
      String email, String password, String fullName, String phone) async {
    try {
      _isLoading = true;
      notifyListeners();
      print('AuthProvider signUp: $email');
      final user = await _supabase.signUp(email, password, fullName, phone);
      print('AuthProvider signUp result: ${user != null}');
      _isLoading = false;
      notifyListeners();
      // Trigger stream to update _user
      return user != null;
    } catch (e) {
      print('AuthProvider signUp error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _supabase.signOut();
    _user = null;
    notifyListeners();
  }
}
