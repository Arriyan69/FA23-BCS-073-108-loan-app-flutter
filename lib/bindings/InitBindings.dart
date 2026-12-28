import 'package:get/get.dart';
import '../data/repos/AuthRepo.dart';
import '../data/repos/UserRepo.dart';
import '../data/repos/LoanRepo.dart'; // ✅ Import this

class InitBindings extends Bindings {
  @override
  void dependencies() {
    //Get.lazyPut(() => Authrepo(), fenix: true);
    Get.lazyPut(() => Authrepo(), fenix: true);
    Get.lazyPut(() => UserRepo(), fenix: true);
    Get.lazyPut(() => LoanRepo(), fenix: true); // ✅ Add this line!
  }
}