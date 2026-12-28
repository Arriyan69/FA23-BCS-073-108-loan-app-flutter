import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/UserModel.dart';

class UserRepo {
  CollectionReference userCollection = FirebaseFirestore.instance.collection('users');

  // 1. Save User (Existing)
  Future<void> saveUser(UserModel user) async {
    await userCollection.doc(user.id).set(user.toMap());
  }

  // 2. Load User (Existing)
  Future<UserModel?> loadUser(String uid) async {
    try {
      DocumentSnapshot doc = await userCollection.doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      print("Error loading user: $e");
    }
    return null;
  }

  // 3. Submit KYC (Existing)
  Future<void> submitKYC(String uid, String cnic, String phone) async {
    await userCollection.doc(uid).update({
      'cnic': cnic,
      'phoneNumber': phone,
      'verificationStatus': 'pending', // Sets status to pending
    });
  }
  // 4. Get All Pending Verifications
  Stream<List<UserModel>> getPendingVerifications() {
    return userCollection
        .where('verificationStatus', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList());
  }

  // 5. Approve User
  Future<void> approveUser(String uid) async {
    await userCollection.doc(uid).update({'verificationStatus': 'verified'});
  }

  // 6. Reject User
  Future<void> rejectUser(String uid) async {
    await userCollection.doc(uid).update({'verificationStatus': 'rejected'});
  }
}