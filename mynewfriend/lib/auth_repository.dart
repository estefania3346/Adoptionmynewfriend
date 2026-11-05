class AuthRepository {
  const AuthRepository();

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      return false;
    }

    return true;
  }
}

