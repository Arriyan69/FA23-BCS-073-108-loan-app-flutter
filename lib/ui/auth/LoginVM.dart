import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../data/repos/AuthRepo.dart';
import '../../data/repos/UserRepo.dart';
import '../../models/UserModel.dart';

class Loginvm extends GetxController {
  Authrepo authrepo = Get.find();
  UserRepo userRepo = Get.find();

  var isLoading = false.obs;

  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Email & Password required");
      return;
    }

    isLoading.value = true;

    try {
      var userCredential = await authrepo.login(email, password);
      User? user = userCredential.user;

      if (user == null) {
        isLoading.value = false;
        Get.snackbar("Error", "Login failed");
        return;
      }



      // Load User Data
      UserModel? dbUser = await userRepo.loadUser(user.uid);

      if (dbUser == null) {
        isLoading.value = false;
        Get.snackbar("Error", "User data not found in Firestore");
        return;
      }

      // ✅ Navigate based on Role
      if (dbUser.role == "admin") {
        Get.offAllNamed("/adminHome");
      } else {
        Get.offAllNamed("/home");
      }

    } on FirebaseAuthException catch (e) {
      Get.snackbar("Login Error", e.message ?? "Failed");
    } finally {
      // ✅ Always stop loading
      isLoading.value = false;
    }
  }
}