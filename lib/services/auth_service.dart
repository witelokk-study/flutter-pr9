class AuthService {
  bool _hasAccount = false;
  bool _loggedIn = false;

  Future<bool> hasAccount() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _hasAccount;
  }

  Future<bool> login(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (!_hasAccount) return false;
    _loggedIn = true;
    return true;
  }

  Future<bool> register(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _hasAccount = true;
    _loggedIn = true;
    return true;
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 150));
    _loggedIn = false;
  }

  bool get isLoggedIn => _loggedIn;
}
