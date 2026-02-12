import 'dart:io';

class ContactModel {
  String name;
  String phoneNumber;
  String email;
  File? image;

  ContactModel({
    required this.name,
    required this.phoneNumber,
    required this.email,
    this.image,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'email': email,
      'imagePath': image?.path,
    };
  }

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      name: json['name'],
      phoneNumber: json['phoneNumber'],
      email: json['email'],
      image: json['imagePath'] != null ? File(json['imagePath']) : null,
    );
  }
}
