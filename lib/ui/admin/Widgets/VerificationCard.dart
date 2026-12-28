import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/repos/UserRepo.dart';
import '../../../models/UserModel.dart';

class VerificationCard extends StatelessWidget {
  final UserModel user;

  // We use Get.find() inside here to keep the main file clean
  final UserRepo userRepo = Get.find();

  VerificationCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.orange,
          child: Icon(Icons.priority_high, color: Colors.white),
        ),
        title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text("Requesting Identity Verification"),
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _infoRow("CNIC:", user.cnic),
                _infoRow("Phone:", user.phoneNumber),
                _infoRow("Email:", user.email),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.close, color: Colors.red),
                        label: const Text("Reject", style: TextStyle(color: Colors.red)),
                        onPressed: () {
                          userRepo.rejectUser(user.id);
                          Get.snackbar("Rejected", "User verification denied");
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                        icon: const Icon(Icons.check),
                        label: const Text("Approve"),
                        onPressed: () {
                          userRepo.approveUser(user.id);
                          Get.snackbar("Success", "User Verified!");
                        },
                      ),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          SizedBox(width: 60, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}