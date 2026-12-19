import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/local_storage_service.dart';

class UserProvider extends ChangeNotifier {
  final _storage = LocalStorageService();
  User? _user;

  User? get user => _user;
  bool get hasUser => _user != null;

  Future<void> init() async {
    _user = await _storage.loadUser();
    notifyListeners();
  }

  Future<void> setUser(User user) async {
    _user = user;
    await _storage.saveUser(user);
    notifyListeners();
  }

  void clearUser() {
    _user = null;
    notifyListeners();
  }
}
