import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/contact_model.dart';
import '../models/call_model.dart';
import '../models/loan_application_model.dart';
import '../models/user_model.dart';

class ExportService {
  // Export Contacts to Excel
  static Future<String> exportContactsToExcel(List<ContactModel> contacts) async {
    try {
      var excel = Excel.createExcel();
      Sheet sheet = excel['Contacts'];

      // Headers
      List<CellValue> headers = [
        TextCellValue('ID'),
        TextCellValue('Name'),
        TextCellValue('Phone'),
        TextCellValue('Email'),
        TextCellValue('Address'),
        TextCellValue('City'),
        TextCellValue('State'),
        TextCellValue('Status'),
        TextCellValue('Loan Type'),
        TextCellValue('Assigned To'),
        TextCellValue('Total Calls'),
        TextCellValue('Created At'),
        TextCellValue('Last Call Date'),
      ];
      sheet.appendRow(headers);

      // Data Rows
      for (var contact in contacts) {
        List<CellValue> row = [
          TextCellValue(contact.id ?? ''),
          TextCellValue(contact.name),
          TextCellValue(contact.phone),
          TextCellValue(contact.email),
          TextCellValue(contact.address),
          TextCellValue(contact.city),
          TextCellValue(contact.state),
          TextCellValue(contact.status),
          TextCellValue(contact.loanType ?? 'N/A'),
          TextCellValue(contact.assignedToName ?? 'Unassigned'),
          IntCellValue(contact.totalCalls),
          TextCellValue(DateFormat('dd/MM/yyyy').format(contact.createdAt)),
          TextCellValue(
            contact.lastCallDate != null
                ? DateFormat('dd/MM/yyyy').format(contact.lastCallDate!)
                : 'N/A',
          ),
        ];
        sheet.appendRow(row);
      }

      // Auto-fit columns
      for (var i = 0; i < 13; i++) {
        sheet.setColumnWidth(i, 20);
      }

      // Save file
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filePath = '${directory.path}/contacts_$timestamp.xlsx';

      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);

      return filePath;
    } catch (e) {
      throw Exception('Error exporting contacts: ${e.toString()}');
    }
  }

  // Export Calls to Excel
  static Future<String> exportCallsToExcel(List<CallModel> calls) async {
    try {
      var excel = Excel.createExcel();
      Sheet sheet = excel['Call Reports'];

      // Headers
      List<CellValue> headers = [
        TextCellValue('ID'),
        TextCellValue('Contact Name'),
        TextCellValue('Contact Phone'),
        TextCellValue('Employee Name'),
        TextCellValue('Duration (seconds)'),
        TextCellValue('Duration (formatted)'),
        TextCellValue('Status'),
        TextCellValue('Notes'),
        TextCellValue('Call Date'),
        TextCellValue('Callback Date'),
      ];
      sheet.appendRow(headers);

      // Data Rows
      for (var call in calls) {
        final duration = _formatDuration(call.duration);

        List<CellValue> row = [
          TextCellValue(call.id ?? ''),
          TextCellValue(call.contactName),
          TextCellValue(call.contactPhone),
          TextCellValue(call.employeeName),
          IntCellValue(call.duration),
          TextCellValue(duration),
          TextCellValue(call.status),
          TextCellValue(call.notes ?? 'N/A'),
          TextCellValue(DateFormat('dd/MM/yyyy HH:mm').format(call.callDate)),
          TextCellValue(
            call.callbackDate != null
                ? DateFormat('dd/MM/yyyy').format(call.callbackDate!)
                : 'N/A',
          ),
        ];
        sheet.appendRow(row);
      }

      // Auto-fit columns
      for (var i = 0; i < 10; i++) {
        sheet.setColumnWidth(i, 20);
      }

      // Save file
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filePath = '${directory.path}/calls_$timestamp.xlsx';

      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);

      return filePath;
    } catch (e) {
      throw Exception('Error exporting calls: ${e.toString()}');
    }
  }

  // Export Loan Applications to Excel
  static Future<String> exportLoanApplicationsToExcel(
      List<LoanApplicationModel> applications,
      ) async {
    try {
      var excel = Excel.createExcel();
      Sheet sheet = excel['Loan Applications'];

      // Headers
      List<CellValue> headers = [
        TextCellValue('ID'),
        TextCellValue('Contact Name'),
        TextCellValue('Employee Name'),
        TextCellValue('Loan Type'),
        TextCellValue('Application Status'),
        TextCellValue('Submitted At'),
        TextCellValue('Form Data'),
      ];
      sheet.appendRow(headers);

      // Data Rows
      for (var app in applications) {
        final formDataString = _formatFormData(app.formData);

        List<CellValue> row = [
          TextCellValue(app.id ?? ''),
          TextCellValue(app.contactName),
          TextCellValue(app.employeeName),
          TextCellValue(app.loanType),
          TextCellValue(app.applicationStatus),
          TextCellValue(DateFormat('dd/MM/yyyy HH:mm').format(app.submittedAt)),
          TextCellValue(formDataString),
        ];
        sheet.appendRow(row);
      }

      // Auto-fit columns
      for (var i = 0; i < 7; i++) {
        sheet.setColumnWidth(i, 25);
      }

      // Save file
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filePath = '${directory.path}/loan_applications_$timestamp.xlsx';

      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);

      return filePath;
    } catch (e) {
      throw Exception('Error exporting loan applications: ${e.toString()}');
    }
  }

  // Export Employees to Excel
  static Future<String> exportEmployeesToExcel(List<UserModel> employees) async {
    try {
      var excel = Excel.createExcel();
      Sheet sheet = excel['Employees'];

      // Headers
      List<CellValue> headers = [
        TextCellValue('ID'),
        TextCellValue('Name'),
        TextCellValue('Email'),
        TextCellValue('Phone'),
        TextCellValue('Role'),
        TextCellValue('Status'),
        TextCellValue('Created At'),
      ];
      sheet.appendRow(headers);

      // Data Rows
      for (var employee in employees) {
        List<CellValue> row = [
          TextCellValue(employee.id ?? ''),
          TextCellValue(employee.name),
          TextCellValue(employee.email),
          TextCellValue(employee.phone),
          TextCellValue(employee.role),
          TextCellValue(employee.isActive ? 'Active' : 'Inactive'),
          TextCellValue(DateFormat('dd/MM/yyyy').format(employee.createdAt)),
        ];
        sheet.appendRow(row);
      }

      // Auto-fit columns
      for (var i = 0; i < 7; i++) {
        sheet.setColumnWidth(i, 20);
      }

      // Save file
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filePath = '${directory.path}/employees_$timestamp.xlsx';

      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);

      return filePath;
    } catch (e) {
      throw Exception('Error exporting employees: ${e.toString()}');
    }
  }

  // Share Excel File
  static Future<void> shareExcelFile(String filePath, String fileName) async {
    try {
      await Share.shareXFiles(
        [XFile(filePath)],
        subject: fileName,
        text: 'Exported data from LoanConnect',
      );
    } catch (e) {
      throw Exception('Error sharing file: ${e.toString()}');
    }
  }

  // Helper: Format Duration
  static String _formatDuration(int seconds) {
    if (seconds < 60) {
      return '${seconds}s';
    } else if (seconds < 3600) {
      final minutes = seconds ~/ 60;
      final remainingSeconds = seconds % 60;
      return '${minutes}m ${remainingSeconds}s';
    } else {
      final hours = seconds ~/ 3600;
      final minutes = (seconds % 3600) ~/ 60;
      return '${hours}h ${minutes}m';
    }
  }

  // Helper: Format Form Data
  static String _formatFormData(Map<String, dynamic> formData) {
    final buffer = StringBuffer();
    formData.forEach((key, value) {
      buffer.write('$key: $value; ');
    });
    return buffer.toString();
  }

  // Import Contacts from CSV
  static Future<List<Map<String, dynamic>>> importContactsFromCSV(
      String filePath,
      ) async {
    try {
      final file = File(filePath);
      final contents = await file.readAsString();

      final lines = contents.split('\n');
      if (lines.isEmpty) {
        throw Exception('CSV file is empty');
      }

      // Parse header
      final headers = lines[0].split(',').map((e) => e.trim()).toList();

      // Parse data rows
      final List<Map<String, dynamic>> contacts = [];

      for (var i = 1; i < lines.length; i++) {
        if (lines[i].trim().isEmpty) continue;

        final values = lines[i].split(',').map((e) => e.trim()).toList();

        if (values.length == headers.length) {
          final Map<String, dynamic> contact = {};
          for (var j = 0; j < headers.length; j++) {
            contact[headers[j].toLowerCase()] = values[j];
          }
          contacts.add(contact);
        }
      }

      return contacts;
    } catch (e) {
      throw Exception('Error importing CSV: ${e.toString()}');
    }
  }

  // Import Contacts from Excel
  static Future<List<Map<String, dynamic>>> importContactsFromExcel(
      String filePath,
      ) async {
    try {
      final bytes = File(filePath).readAsBytesSync();
      final excel = Excel.decodeBytes(bytes);

      final List<Map<String, dynamic>> contacts = [];

      for (var table in excel.tables.keys) {
        final sheet = excel.tables[table];
        if (sheet == null || sheet.rows.isEmpty) continue;

        // Get headers from first row
        final headers = sheet.rows[0]
            .map((cell) => cell?.value?.toString().toLowerCase() ?? '')
            .toList();

        // Parse data rows
        for (var i = 1; i < sheet.rows.length; i++) {
          final row = sheet.rows[i];
          final Map<String, dynamic> contact = {};

          for (var j = 0; j < headers.length && j < row.length; j++) {
            if (headers[j].isNotEmpty) {
              contact[headers[j]] = row[j]?.value?.toString() ?? '';
            }
          }

          if (contact.isNotEmpty) {
            contacts.add(contact);
          }
        }
      }

      return contacts;
    } catch (e) {
      throw Exception('Error importing Excel: ${e.toString()}');
    }
  }
}