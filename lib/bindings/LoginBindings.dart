import 'package:get/get.dart';
import '../ui/auth/LoginVM.dart';

class Loginbindings extends Bindings {
  @override
  void dependencies() {
    //    Get.lazyPut(() => Loginvm());
    Get.lazyPut(() => Loginvm());
  }
}