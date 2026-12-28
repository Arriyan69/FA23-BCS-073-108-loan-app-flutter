import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Needed for input formatters
import 'package:get/get.dart';
import '../../data/repos/UserRepo.dart';
import '../../data/repos/AuthRepo.dart';

class KYCSubmissionPage extends StatefulWidget {
  @override
  State<KYCSubmissionPage> createState() => _KYCSubmissionPageState();
}

class _KYCSubmissionPageState extends State<KYCSubmissionPage> {
  final TextEditingController cnicController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final UserRepo userRepo = Get.find();
  final Authrepo authRepo = Get.find();
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify Identity")),
      body: SingleChildScrollView( // Added scroll view for smaller screens
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.shield, size: 80, color: Colors.blueAccent),
            const SizedBox(height: 20),
            const Text(
              "Identity Verification",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Please enter your official details accurately.\nThese will be reviewed by an Admin.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),

            // --- CNIC FIELD ---
            TextField(
              controller: cnicController,
              keyboardType: TextInputType.number,
              // Allow only numbers and hyphens
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9-]')),
                LengthLimitingTextInputFormatter(15), // 13 digits + 2 hyphens
              ],
              decoration: const InputDecoration(
                labelText: "CNIC Number",
                hintText: "12345-1234567-1",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.credit_card),
                helperText: "Format: xxxxx-xxxxxxx-x",
              ),
            ),
            const SizedBox(height: 20),

            // --- PHONE FIELD ---
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              // Allow only numbers
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11),
              ],
              decoration: const InputDecoration(
                labelText: "Phone Number",
                hintText: "03001234567",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
                helperText: "Format: 03xxxxxxxx (11 digits)",
              ),
            ),
            const SizedBox(height: 40),

            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: _submitKYC,
              child: const Text("SUBMIT FOR REVIEW", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _submitKYC() async {
    String cnic = cnicController.text.trim();
    String phone = phoneController.text.trim();

    // 1. Check Empty
    if (cnic.isEmpty || phone.isEmpty) {
      Get.snackbar("Error", "Please fill all fields", backgroundColor: Colors.red.withOpacity(0.2));
      return;
    }

    // 2. Validate CNIC Format (xxxxx-xxxxxxx-x)
    // RegExp logic: 5 digits, hyphen, 7 digits, hyphen, 1 digit
    RegExp cnicRegex = RegExp(r'^\d{5}-\d{7}-\d{1}$');
    if (!cnicRegex.hasMatch(cnic)) {
      Get.snackbar("Invalid CNIC", "Please enter a valid CNIC (e.g., 12345-1234567-1)", backgroundColor: Colors.red.withOpacity(0.2));
      return;
    }

    // 3. Validate Phone Format (03xxxxxxxxx)
    // RegExp logic: Starts with '03', followed by 9 digits
    RegExp phoneRegex = RegExp(r'^03\d{9}$');
    if (!phoneRegex.hasMatch(phone)) {
      Get.snackbar("Invalid Phone", "Phone number must start with 03 and be 11 digits long.", backgroundColor: Colors.red.withOpacity(0.2));
      return;
    }

    setState(() => isLoading = true);

    try {
      String uid = authRepo.getCurrentUser()!.uid;

      // Submit to Database
      await userRepo.submitKYC(uid, cnic, phone);

      Get.back(); // Go back to Dashboard
      Get.snackbar("Submitted", "Your profile is under review.", backgroundColor: Colors.green.withOpacity(0.2));
    } catch (e) {
      Get.snackbar("Error", "Submission failed: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }
}