import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact_model.dart';
import '../services/firebase_service.dart';

class ContactRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add new contact (DYNAMIC)
  Future<String> addContact(ContactModel contact) async {
    try {
      final docRef = await _firestore.collection('contacts').add(contact.toMap());
      print('✅ Contact added: ${contact.name} (${docRef.id})');
      return docRef.id;
    } catch (e) {
      throw Exception('Error adding contact: ${e.toString()}');
    }
  }

  // Bulk add contacts (DYNAMIC - for CSV/Excel import)
  Future<int> bulkAddContacts(
      List<ContactModel> contacts,
      String uploadedBy,
      ) async {
    try {
      final batch = _firestore.batch();
      int count = 0;

      for (var contact in contacts) {
        final docRef = _firestore.collection('contacts').doc();
        batch.set(docRef, contact.toMap());
        count++;
      }

      await batch.commit();
      print('✅ Bulk added $count contacts');
      return count;
    } catch (e) {
      throw Exception('Error bulk adding contacts: ${e.toString()}');
    }
  }

  // Get all contacts
  Future<List<ContactModel>> getAllContacts() async {
    try {
      final snapshot = await _firestore
          .collection('contacts')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => ContactModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Error getting contacts: ${e.toString()}');
    }
  }

  // Get contacts by employee ID
  Future<List<ContactModel>> getContactsByEmployee(String employeeId) async {
    try {
      final snapshot = await _firestore
          .collection('contacts')
          .where('assignedTo', isEqualTo: employeeId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => ContactModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Error getting employee contacts: ${e.toString()}');
    }
  }

  // Get unassigned contacts
  Future<List<ContactModel>> getUnassignedContacts() async {
    try {
      final snapshot = await _firestore
          .collection('contacts')
          .where('assignedTo', isNull: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => ContactModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Error getting unassigned contacts: ${e.toString()}');
    }
  }

  // Get contacts by status
  Future<List<ContactModel>> getContactsByStatus(String status) async {
    try {
      final snapshot = await _firestore
          .collection('contacts')
          .where('status', isEqualTo: status)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => ContactModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Error getting contacts by status: ${e.toString()}');
    }
  }

  // Update contact
  Future<void> updateContact(String contactId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('contacts').doc(contactId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Contact updated: $contactId');
    } catch (e) {
      throw Exception('Error updating contact: ${e.toString()}');
    }
  }

  // Assign contact to employee
  Future<void> assignContact(
      String contactId,
      String employeeId,
      String employeeName,
      ) async {
    try {
      await _firestore.collection('contacts').doc(contactId).update({
        'assignedTo': employeeId,
        'assignedToName': employeeName,
        'status': 'assigned',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Contact assigned to $employeeName');
    } catch (e) {
      throw Exception('Error assigning contact: ${e.toString()}');
    }
  }

  // Update contact status after call
  Future<void> updateContactAfterCall(
      String contactId,
      String status,
      String? loanType,
      ) async {
    try {
      await _firestore.collection('contacts').doc(contactId).update({
        'status': status,
        'loanType': loanType,
        'lastCallDate': FieldValue.serverTimestamp(),
        'totalCalls': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Contact status updated: $status');
    } catch (e) {
      throw Exception('Error updating contact after call: ${e.toString()}');
    }
  }

  // Delete contact
  Future<void> deleteContact(String contactId) async {
    try {
      await _firestore.collection('contacts').doc(contactId).delete();
      print('✅ Contact deleted: $contactId');
    } catch (e) {
      throw Exception('Error deleting contact: ${e.toString()}');
    }
  }

  // Stream contacts (real-time updates)
  Stream<List<ContactModel>> streamAllContacts() {
    return _firestore
        .collection('contacts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => ContactModel.fromFirestore(doc)).toList());
  }

  // Stream employee contacts
  Stream<List<ContactModel>> streamEmployeeContacts(String employeeId) {
    return _firestore
        .collection('contacts')
        .where('assignedTo', isEqualTo: employeeId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => ContactModel.fromFirestore(doc)).toList());
  }

  // Get contact by ID
  Future<ContactModel?> getContactById(String contactId) async {
    try {
      final doc = await _firestore.collection('contacts').doc(contactId).get();
      if (doc.exists) {
        return ContactModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting contact: ${e.toString()}');
    }
  }

  // Search contacts
  Future<List<ContactModel>> searchContacts(String query) async {
    try {
      final snapshot = await _firestore
          .collection('contacts')
          .orderBy('name')
          .startAt([query])
          .endAt([query + '\uf8ff'])
          .get();

      return snapshot.docs.map((doc) => ContactModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Error searching contacts: ${e.toString()}');
    }
  }

  // Get contacts count by status
  Future<Map<String, int>> getContactsCountByStatus() async {
    try {
      final snapshot = await _firestore.collection('contacts').get();

      final Map<String, int> statusCount = {};

      for (var doc in snapshot.docs) {
        final contact = ContactModel.fromFirestore(doc);
        statusCount[contact.status] = (statusCount[contact.status] ?? 0) + 1;
      }

      return statusCount;
    } catch (e) {
      throw Exception('Error getting status count: ${e.toString()}');
    }
  }
}