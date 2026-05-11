import 'package:cloud_firestore/cloud_firestore.dart';

class CallModel {
  final String? id;
  final String contactId;
  final String contactName;
  final String contactPhone;
  final String employeeId;
  final String employeeName;
  final int duration; // in seconds
  final String status; // interested, not_interested, no_answer, etc.
  final String? notes;
  final DateTime callDate;
  final DateTime? callbackDate;

  CallModel({
    this.id,
    required this.contactId,
    required this.contactName,
    required this.contactPhone,
    required this.employeeId,
    required this.employeeName,
    required this.duration,
    required this.status,
    this.notes,
    required this.callDate,
    this.callbackDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'contactId': contactId,
      'contactName': contactName,
      'contactPhone': contactPhone,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'duration': duration,
      'status': status,
      'notes': notes,
      'callDate': Timestamp.fromDate(callDate),
      'callbackDate': callbackDate != null ? Timestamp.fromDate(callbackDate!) : null,
    };
  }

  factory CallModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CallModel(
      id: doc.id,
      contactId: data['contactId'] ?? '',
      contactName: data['contactName'] ?? '',
      contactPhone: data['contactPhone'] ?? '',
      employeeId: data['employeeId'] ?? '',
      employeeName: data['employeeName'] ?? '',
      duration: data['duration'] ?? 0,
      status: data['status'] ?? '',
      notes: data['notes'],
      callDate: (data['callDate'] as Timestamp).toDate(),
      callbackDate: data['callbackDate'] != null
          ? (data['callbackDate'] as Timestamp).toDate()
          : null,
    );
  }

  factory CallModel.fromMap(Map<String, dynamic> map, String id) {
    return CallModel(
      id: id,
      contactId: map['contactId'] ?? '',
      contactName: map['contactName'] ?? '',
      contactPhone: map['contactPhone'] ?? '',
      employeeId: map['employeeId'] ?? '',
      employeeName: map['employeeName'] ?? '',
      duration: map['duration'] ?? 0,
      status: map['status'] ?? '',
      notes: map['notes'],
      callDate: (map['callDate'] as Timestamp).toDate(),
      callbackDate: map['callbackDate'] != null
          ? (map['callbackDate'] as Timestamp).toDate()
          : null,
    );
  }
}