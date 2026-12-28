import 'package:firebase_auth/firebase_auth.dart';

class Authrepo {
  // Signs in a user with email and password
  Future<UserCredential> login(String email, String password) async {
    return await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
  }

  // Creates a new user account
  Future<UserCredential> signup(String email, String password) async {
    return await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
  }

  // Gets the currently logged in user
  User? getCurrentUser() {
    return FirebaseAuth.instance.currentUser;
  }

  // Signs out the user
  Future<void> logout() {
    return FirebaseAuth.instance.signOut();
  }
}