import 'package:cloud_firestore/cloud_firestore.dart';

class LoanApplicationModel {
  final String? id;
  final String contactId;
  final String contactName;
  final String employeeId;
  final String employeeName;
  final String loanType; // home, personal, business, education, vehicle, gold, agriculture
  final Map<String, dynamic> formData; // Dynamic form fields
  final DateTime submittedAt;
  final String applicationStatus; // pending, approved, rejected

  LoanApplicationModel({
    this.id,
    required this.contactId,
    required this.contactName,
    required this.employeeId,
    required this.employeeName,
    required this.loanType,
    required this.formData,
    required this.submittedAt,
    this.applicationStatus = 'pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'contactId': contactId,
      'contactName': contactName,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'loanType': loanType,
      'formData': formData,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'applicationStatus': applicationStatus,
    };
  }

  factory LoanApplicationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LoanApplicationModel(
      id: doc.id,
      contactId: data['contactId'] ?? '',
      contactName: data['contactName'] ?? '',
      employeeId: data['employeeId'] ?? '',
      employeeName: data['employeeName'] ?? '',
      loanType: data['loanType'] ?? '',
      formData: Map<String, dynamic>.from(data['formData'] ?? {}),
      submittedAt: (data['submittedAt'] as Timestamp).toDate(),
      applicationStatus: data['applicationStatus'] ?? 'pending',
    );
  }

  factory LoanApplicationModel.fromMap(Map<String, dynamic> map, String id) {
    return LoanApplicationModel(
      id: id,
      contactId: map['contactId'] ?? '',
      contactName: map['contactName'] ?? '',
      employeeId: map['employeeId'] ?? '',
      employeeName: map['employeeName'] ?? '',
      loanType: map['loanType'] ?? '',
      formData: Map<String, dynamic>.from(map['formData'] ?? {}),
      submittedAt: (map['submittedAt'] as Timestamp).toDate(),
      applicationStatus: map['applicationStatus'] ?? 'pending',
    );
  }
}