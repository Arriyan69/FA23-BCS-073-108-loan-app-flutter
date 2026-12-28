import 'package:get/get.dart';
import '../ui/auth/SignUpVM.dart';

class SignupBindings extends Bindings {
  @override
  void dependencies() {
    // Only inject the ViewModel
    Get.lazyPut(() => Signupvm());
  }
}