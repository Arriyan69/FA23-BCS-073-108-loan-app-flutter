class UserModel {
  String id;
  String email;
  String role; // "borrower" | "admin"
  String name;
  bool isActive;
  String verificationStatus; // "unverified", "pending", "verified", "rejected"
  String cnic;
  String phoneNumber;

  UserModel({
    required this.id,
    required this.email,
    required this.role,
    required this.name,
    required this.isActive,
    this.verificationStatus = "unverified",
    this.cnic = "",
    this.phoneNumber = "",
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'role': role,
      'name': name,
      'isActive': isActive,
      'verificationStatus': verificationStatus,
      'cnic': cnic,
      'phoneNumber': phoneNumber,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'borrower',
      name: map['name'] ?? '',
      isActive: map['isActive'] ?? true,
      verificationStatus: map['verificationStatus'] ?? 'unverified',
      cnic: map['cnic'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
    );
  }
}