import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:animate_do/animate_do.dart';
import '../constants/app_colors.dart';
import 'custom_button.dart';
import '../../data/models/contact_model.dart';
import '../../data/models/loan_application_model.dart';

class BaseLoanForm extends StatefulWidget {
  final ContactModel contact;
  final String employeeId;
  final String employeeName;
  final String loanType;
  final String formTitle;
  final IconData formIcon;
  final Color formColor;
  final GlobalKey<FormState> formKey;
  final List<Widget> formFields;
  final Map<String, dynamic> Function() getFormData;

  const BaseLoanForm({
    super.key,
    required this.contact,
    required this.employeeId,
    required this.employeeName,
    required this.loanType,
    required this.formTitle,
    required this.formIcon,
    required this.formColor,
    required this.formKey,
    required this.formFields,
    required this.getFormData,
  });

  @override
  State<BaseLoanForm> createState() => _BaseLoanFormState();
}

class _BaseLoanFormState extends State<BaseLoanForm> {
  bool _isSubmitting = false;

  Future<void> _submitForm() async {
    if (!widget.formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final formData = widget.getFormData();

      // Create loan application
      final application = LoanApplicationModel(
        contactId: widget.contact.id!,
        contactName: widget.contact.name,
        employeeId: widget.employeeId,
        employeeName: widget.employeeName,
        loanType: widget.loanType,
        formData: formData,
        submittedAt: DateTime.now(),
      );

      // Save to Firestore
      await FirebaseFirestore.instance
          .collection('loan_applications')
          .add(application.toMap());

      // Update contact with loan type
      await FirebaseFirestore.instance
          .collection('contacts')
          .doc(widget.contact.id)
          .update({
        'loanType': widget.loanType,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      setState(() => _isSubmitting = false);

      if (mounted) {
        // Show success dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.success, size: 32),
                const SizedBox(width: 12),
                const Text('Success!'),
              ],
            ),
            content: Text(
              'Loan application for ${widget.contact.name} has been submitted successfully.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  // Pop dialog
                  Navigator.pop(context);
                  // Pop form
                  Navigator.pop(context);
                  // Pop loan type selection
                  Navigator.pop(context);
                  // Pop call screen
                  Navigator.pop(context);
                  // Pop customer detail
                  Navigator.pop(context, true);
                },
                child: const Text('Done'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      _showError('Error submitting application: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.formTitle),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: widget.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              FadeInDown(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [widget.formColor, widget.formColor.withOpacity(0.7)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(widget.formIcon, color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.formTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'For ${widget.contact.name}',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Form Fields
              ...widget.formFields.asMap().entries.map((entry) {
                return FadeInUp(
                  delay: Duration(milliseconds: (entry.key + 1) * 100),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: entry.value,
                  ),
                );
              }).toList(),

              const SizedBox(height: 24),

              // Submit Button
              FadeInUp(
                delay: Duration(milliseconds: (widget.formFields.length + 1) * 100),
                child: CustomButton(
                  text: 'Submit Application',
                  onPressed: _submitForm,
                  isLoading: _isSubmitting,
                  icon: Icons.send,
                  backgroundColor: widget.formColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }
}