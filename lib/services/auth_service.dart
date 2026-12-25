import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> signIn() async {
    final user = _auth.currentUser;

    if (user != null) {
      return user.uid;
    }

    final credential = await _auth.signInAnonymously();

    return credential.user!.uid;
  }
}
