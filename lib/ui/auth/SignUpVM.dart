import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../data/repos/AuthRepo.dart';
import '../../data/repos/UserRepo.dart';
import '../../models/UserModel.dart';

class Signupvm extends GetxController {
  Authrepo authrepo = Get.find();
  UserRepo userRepo = Get.find();
  var isLoading = false.obs;

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    try {
      var userCredential = await authrepo.signup(email, password);

      if (userCredential.user != null) {
        UserModel user = UserModel(
            id: userCredential.user!.uid,
            email: email,
            role: "borrower",
            name: name,
            isActive: true,
            verificationStatus: "unverified"
        );

        await userRepo.saveUser(user);

        Get.snackbar("Success", "Account created!");
        Get.offAllNamed("/login");
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar("Error", e.message ?? "Failed");
    } finally {
      isLoading.value = false;
    }
  }
}