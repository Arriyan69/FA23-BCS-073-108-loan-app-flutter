import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Pages
import 'ui/auth/LoginPage.dart';
import 'ui/auth/SignUpPage.dart';
import 'ui/borrower/BorrowerHome.dart';
import 'ui/admin/AdminHome.dart';

// Bindings
import 'bindings/InitBindings.dart';
import 'bindings/LoginBindings.dart';
import 'bindings/SignupBindings.dart';
import 'core/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,

      initialBinding: InitBindings(),

      initialRoute: '/login',
      getPages: [
        GetPage(
            name: '/login',
            page: () => LoginPage(),
            binding: Loginbindings()
        ),
        GetPage(
            name: '/signup',
            page: () => SignupPage(),
            binding: SignupBindings()
        ),
        GetPage(
            name: '/home',
            page: () => BorrowerHome()
        ),
        GetPage(
            name: '/adminHome',
            page: () => AdminHome()
        ),
      ],
    );
  }
}