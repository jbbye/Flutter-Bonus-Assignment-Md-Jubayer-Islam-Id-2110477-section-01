import 'package:cloud_firestore/cloud_firestore.dart';

class CardDataModel {
  String? id;
  String title;
  String description;
  DateTime? createdAt;
  String assignedTo;
  String phoneNumber;
  String password;

  CardDataModel({
    this.id,
    required this.title,
    required this.description,
    this.createdAt,
    this.assignedTo = '',
    required this.phoneNumber,
    required this.password,
  });

  factory CardDataModel.fromJson(Map<String, dynamic> json, String documentId) {
    return CardDataModel(
      id: documentId,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      createdAt:
          json['createdAt'] != null
              ? (json['createdAt'] as Timestamp).toDate()
              : null,
      assignedTo: json['assignedTo'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      password: json['password'] ?? '',
    );
  }

  String get subtitle {
    if (assignedTo.isEmpty && phoneNumber.isEmpty) {
      return description;
    }
    return 'Assigned to: $assignedTo\nPhone: $phoneNumber\n\nDescription: $description';
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'assignedTo': assignedTo,
      'phoneNumber': phoneNumber,
      'password': password,
    };
  }
}
