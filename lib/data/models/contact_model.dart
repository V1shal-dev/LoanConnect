import 'package:cloud_firestore/cloud_firestore.dart';

class ContactModel {
  final String? id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String city;
  final String state;
  final String? assignedTo; // Employee ID
  final String? assignedToName; // Employee Name
  final String status; // interested, not_interested, no_answer, etc.
  final String? loanType; // home, personal, business, etc.
  final String uploadedBy; // Admin ID
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? lastCallDate;
  final int totalCalls;

  ContactModel({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.state,
    this.assignedTo,
    this.assignedToName,
    this.status = 'unassigned',
    this.loanType,
    required this.uploadedBy,
    required this.createdAt,
    this.updatedAt,
    this.lastCallDate,
    this.totalCalls = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'city': city,
      'state': state,
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'status': status,
      'loanType': loanType,
      'uploadedBy': uploadedBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'lastCallDate': lastCallDate != null ? Timestamp.fromDate(lastCallDate!) : null,
      'totalCalls': totalCalls,
    };
  }

  factory ContactModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ContactModel(
      id: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
      address: data['address'] ?? '',
      city: data['city'] ?? '',
      state: data['state'] ?? '',
      assignedTo: data['assignedTo'],
      assignedToName: data['assignedToName'],
      status: data['status'] ?? 'unassigned',
      loanType: data['loanType'],
      uploadedBy: data['uploadedBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      lastCallDate: data['lastCallDate'] != null
          ? (data['lastCallDate'] as Timestamp).toDate()
          : null,
      totalCalls: data['totalCalls'] ?? 0,
    );
  }

  factory ContactModel.fromMap(Map<String, dynamic> map, String id) {
    return ContactModel(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      assignedTo: map['assignedTo'],
      assignedToName: map['assignedToName'],
      status: map['status'] ?? 'unassigned',
      loanType: map['loanType'],
      uploadedBy: map['uploadedBy'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
      lastCallDate: map['lastCallDate'] != null
          ? (map['lastCallDate'] as Timestamp).toDate()
          : null,
      totalCalls: map['totalCalls'] ?? 0,
    );
  }

  ContactModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? address,
    String? city,
    String? state,
    String? assignedTo,
    String? assignedToName,
    String? status,
    String? loanType,
    String? uploadedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastCallDate,
    int? totalCalls,
  }) {
    return ContactModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedToName: assignedToName ?? this.assignedToName,
      status: status ?? this.status,
      loanType: loanType ?? this.loanType,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastCallDate: lastCallDate ?? this.lastCallDate,
      totalCalls: totalCalls ?? this.totalCalls,
    );
  }
}