import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/base_loan_form.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/contact_model.dart';

class HomeLoanForm extends StatefulWidget {
  final ContactModel contact;
  final String employeeId;
  final String employeeName;

  const HomeLoanForm({
    super.key,
    required this.contact,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  State<HomeLoanForm> createState() => _HomeLoanFormState();
}

class _HomeLoanFormState extends State<HomeLoanForm> {
  final _formKey = GlobalKey<FormState>();
  final _propertyTypeController = TextEditingController();
  final _propertyValueController = TextEditingController();
  final _propertyLocationController = TextEditingController();
  final _loanAmountController = TextEditingController();
  final _loanTenureController = TextEditingController();
  final _monthlyIncomeController = TextEditingController();
  final _employmentTypeController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _workExperienceController = TextEditingController();
  final _panController = TextEditingController();
  final _aadharController = TextEditingController();
  final _coApplicantController = TextEditingController();

  String _constructionStatus = 'ready_to_move';

  @override
  void dispose() {
    _propertyTypeController.dispose();
    _propertyValueController.dispose();
    _propertyLocationController.dispose();
    _loanAmountController.dispose();
    _loanTenureController.dispose();
    _monthlyIncomeController.dispose();
    _employmentTypeController.dispose();
    _companyNameController.dispose();
    _workExperienceController.dispose();
    _panController.dispose();
    _aadharController.dispose();
    _coApplicantController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getFormData() {
    return {
      'property_type': _propertyTypeController.text.trim(),
      'property_value': _propertyValueController.text.trim(),
      'property_location': _propertyLocationController.text.trim(),
      'loan_amount': _loanAmountController.text.trim(),
      'loan_tenure': _loanTenureController.text.trim(),
      'construction_status': _constructionStatus,
      'monthly_income': _monthlyIncomeController.text.trim(),
      'employment_type': _employmentTypeController.text.trim(),
      'company_name': _companyNameController.text.trim(),
      'work_experience': _workExperienceController.text.trim(),
      'pan_number': _panController.text.trim(),
      'aadhar_number': _aadharController.text.trim(),
      'co_applicant': _coApplicantController.text.trim(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoanForm(
      contact: widget.contact,
      employeeId: widget.employeeId,
      employeeName: widget.employeeName,
      loanType: 'home',
      formTitle: 'Home Loan Application',
      formIcon: Icons.home,
      formColor: AppColors.homeLoan,
      formKey: _formKey,
      getFormData: _getFormData,
      formFields: [
        CustomTextField(
          controller: _propertyTypeController,
          label: 'Property Type',
          hint: 'e.g., Apartment, Villa, Plot',
          prefixIcon: Icons.apartment,
          validator: (value) => Validators.validateRequired(value, 'Property type'),
        ),
        CustomTextField(
          controller: _propertyValueController,
          label: 'Property Value (₹)',
          hint: 'e.g., 5000000',
          prefixIcon: Icons.currency_rupee,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _propertyLocationController,
          label: 'Property Location',
          hint: 'Complete address',
          prefixIcon: Icons.location_on,
          maxLines: 2,
          validator: (value) => Validators.validateRequired(value, 'Property location'),
        ),
        CustomTextField(
          controller: _loanAmountController,
          label: 'Loan Amount Required (₹)',
          hint: 'e.g., 4000000',
          prefixIcon: Icons.account_balance,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _loanTenureController,
          label: 'Loan Tenure (Years)',
          hint: 'e.g., 20',
          prefixIcon: Icons.schedule,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateRequired(value, 'Loan tenure'),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Construction Status',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _constructionStatus,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: 'ready_to_move',
                      child: Text('Ready to Move'),
                    ),
                    DropdownMenuItem(
                      value: 'under_construction',
                      child: Text('Under Construction'),
                    ),
                    DropdownMenuItem(
                      value: 'new_construction',
                      child: Text('New Construction'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _constructionStatus = value!);
                  },
                ),
              ),
            ),
          ],
        ),
        CustomTextField(
          controller: _monthlyIncomeController,
          label: 'Monthly Income (₹)',
          hint: 'e.g., 100000',
          prefixIcon: Icons.money,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _employmentTypeController,
          label: 'Employment Type',
          hint: 'e.g., Salaried, Self-Employed',
          prefixIcon: Icons.work,
          validator: (value) => Validators.validateRequired(value, 'Employment type'),
        ),
        CustomTextField(
          controller: _companyNameController,
          label: 'Company/Business Name',
          hint: 'Enter company or business name',
          prefixIcon: Icons.business,
          validator: (value) => Validators.validateRequired(value, 'Company name'),
        ),
        CustomTextField(
          controller: _workExperienceController,
          label: 'Work Experience (Years)',
          hint: 'e.g., 5',
          prefixIcon: Icons.timeline,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateRequired(value, 'Work experience'),
        ),
        CustomTextField(
          controller: _panController,
          label: 'PAN Number',
          hint: 'e.g., ABCDE1234F',
          prefixIcon: Icons.credit_card,
          validator: Validators.validatePAN,
        ),
        CustomTextField(
          controller: _aadharController,
          label: 'Aadhar Number',
          hint: 'e.g., 1234 5678 9012',
          prefixIcon: Icons.badge,
          keyboardType: TextInputType.number,
          validator: Validators.validateAadhar,
        ),
        CustomTextField(
          controller: _coApplicantController,
          label: 'Co-Applicant Name (Optional)',
          hint: 'Spouse/Family member',
          prefixIcon: Icons.people,
        ),
      ],
    );
  }
}