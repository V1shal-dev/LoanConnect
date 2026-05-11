import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/repositories/contact_repository.dart';
import '../../../data/services/export_service.dart';

class ContactUploadScreen extends StatefulWidget {
  final String adminId;

  const ContactUploadScreen({super.key, required this.adminId});

  @override
  State<ContactUploadScreen> createState() => _ContactUploadScreenState();
}

class _ContactUploadScreenState extends State<ContactUploadScreen> {
  final ContactRepository _contactRepository = ContactRepository();
  final _formKey = GlobalKey<FormState>();

  // ✅ NEW METHOD to handle upload button press
  void _handleUploadPress() {
    if (_importedContacts != null && _importedContacts!.isNotEmpty) {
      _uploadContacts();
    } else {
      _showError('Please select a file first');
    }
  }

// Manual Entry Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  bool _isUploading = false;
  String? _selectedFileName;
  List<Map<String, dynamic>>? _importedContacts;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Contacts'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
// Bulk Upload Section
            FadeInDown(
              child: _buildBulkUploadSection(),
            ),
            const SizedBox(height: 32),
            // OR Divider
            FadeInDown(
              delay: const Duration(milliseconds: 200),
              child: Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'OR',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Manual Entry Section
            FadeInUp(
              delay: const Duration(milliseconds: 400),
              child: _buildManualEntrySection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBulkUploadSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.upload_file,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bulk Upload',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Upload CSV or Excel file with contacts',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // File Selection
          if (_selectedFileName != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.success.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.success),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'File Selected',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          _selectedFileName!,
                          style: const TextStyle(fontSize: 12),
                        ),
                        if (_importedContacts != null)
                          Text(
                            '${_importedContacts!.length} contacts found',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedFileName = null;
                        _importedContacts = null;
                      });
                    },
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Upload Buttons
          // Upload Buttons
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Choose File',
                  onPressed: _pickFile,
                  icon: Icons.folder_open,
                  isOutlined: true,
                  height: 48,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: 'Upload',
                  onPressed: _handleUploadPress,  // ✅ NEW METHOD
                  icon: Icons.cloud_upload,
                  isLoading: _isUploading,
                  height: 48,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Format Instructions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: AppColors.info),
                    SizedBox(width: 8),
                    Text(
                      'File Format',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Required columns: name, phone, email, address, city, state',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualEntrySection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.person_add,
                    color: AppColors.secondary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manual Entry',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add contact manually one at a time',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Form Fields
            CustomTextField(
              controller: _nameController,
              label: 'Full Name',
              prefixIcon: Icons.person_outline,
              validator: Validators.validateName,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _phoneController,
              label: 'Phone Number',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.validatePhone,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _emailController,
              label: 'Email Address',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.validateEmail,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _addressController,
              label: 'Address',
              prefixIcon: Icons.location_on_outlined,
              maxLines: 2,
              validator: (value) =>
                  Validators.validateRequired(value, 'Address'),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _cityController,
                    label: 'City',
                    prefixIcon: Icons.location_city_outlined,
                    validator: (value) =>
                        Validators.validateRequired(value, 'City'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    controller: _stateController,
                    label: 'State',
                    prefixIcon: Icons.map_outlined,
                    validator: (value) =>
                        Validators.validateRequired(value, 'State'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Add Button
            CustomButton(
              text: 'Add Contact',
              onPressed: _addManualContact,
              icon: Icons.add,
              isLoading: _isUploading,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'xlsx', 'xls'],
      );
      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        final fileName = result.files.single.name;

        setState(() {
          _selectedFileName = fileName;
          _isUploading = true;
        });

        // Import contacts
        List<Map<String, dynamic>> contacts;
        if (fileName.endsWith('.csv')) {
          contacts = await ExportService.importContactsFromCSV(filePath);
        } else {
          contacts = await ExportService.importContactsFromExcel(filePath);
        }

        setState(() {
          _importedContacts = contacts;
          _isUploading = false;
        });

        _showSuccess('File loaded: ${contacts.length} contacts found');
      }
    } catch (e) {
      setState(() => _isUploading = false);
      _showError('Error loading file: $e');
    }
  }

  Future<void> _uploadContacts() async {
    if (_importedContacts == null || _importedContacts!.isEmpty) {
      _showError('No contacts to upload');
      return;
    }
    setState(() => _isUploading = true);

    try {
      // Convert imported data to ContactModel
      final contacts = _importedContacts!.map((data) {
        return ContactModel(
          name: data['name'] ?? '',
          phone: data['phone'] ?? '',
          email: data['email'] ?? '',
          address: data['address'] ?? '',
          city: data['city'] ?? '',
          state: data['state'] ?? '',
          uploadedBy: widget.adminId,
          createdAt: DateTime.now(),
        );
      }).toList();

      // Bulk add to Firestore
      final count = await _contactRepository.bulkAddContacts(
        contacts,
        widget.adminId,
      );

      setState(() {
        _isUploading = false;
        _selectedFileName = null;
        _importedContacts = null;
      });

      _showSuccess('Successfully uploaded $count contacts');
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _isUploading = false);
      _showError('Error uploading contacts: $e');
    }
  }

  Future<void> _addManualContact() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isUploading = true);

    try {
      final contact = ContactModel(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        uploadedBy: widget.adminId,
        createdAt: DateTime.now(),
      );

      await _contactRepository.addContact(contact);

      setState(() => _isUploading = false);

      // Clear form
      _nameController.clear();
      _phoneController.clear();
      _emailController.clear();
      _addressController.clear();
      _cityController.clear();
      _stateController.clear();

      _showSuccess('Contact added successfully');
    } catch (e) {
      setState(() => _isUploading = false);
      _showError('Error adding contact: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.success),
    );
  }
}
