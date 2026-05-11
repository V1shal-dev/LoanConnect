import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/contact_repository.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/export_service.dart';
import 'contact_detail_screen.dart';

class AllContactsScreen extends StatefulWidget {
  const AllContactsScreen({super.key});

  @override
  State<AllContactsScreen> createState() => _AllContactsScreenState();
}

class _AllContactsScreenState extends State<AllContactsScreen> {
  final ContactRepository _contactRepository = ContactRepository();
  final AuthRepository _authRepository = AuthRepository();

  List<ContactModel> _allContacts = [];
  List<ContactModel> _filteredContacts = [];
  List<UserModel> _employees = [];

  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedStatus = 'All';
  String _selectedEmployee = 'All';

  final List<String> _statusOptions = [
    'All',
    'unassigned',
    'assigned',
    'interested',
    'not_interested',
    'no_answer',
    'callback_requested',
    'wrong_number',
    'rejected',
    'line_busy',
    'not_reachable',
    'follow_up',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final contacts = await _contactRepository.getAllContacts();
      final employees = await _authRepository.getAllEmployees();

      setState(() {
        _allContacts = contacts;
        _filteredContacts = contacts;
        _employees = employees;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error loading data: $e');
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredContacts = _allContacts.where((contact) {
        // Search filter
        final matchesSearch = _searchQuery.isEmpty ||
            contact.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            contact.phone.contains(_searchQuery) ||
            contact.email.toLowerCase().contains(_searchQuery.toLowerCase());

        // Status filter
        final matchesStatus = _selectedStatus == 'All' ||
            contact.status == _selectedStatus;

        // Employee filter
        final matchesEmployee = _selectedEmployee == 'All' ||
            contact.assignedTo == _selectedEmployee;

        return matchesSearch && matchesStatus && matchesEmployee;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Contacts'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _exportToExcel,
            icon: const Icon(Icons.download),
            tooltip: 'Export to Excel',
          ),
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Section
          _buildSearchAndFilters(),

          // Stats Summary
          _buildStatsSummary(),

          // Contacts List
          Expanded(
            child: _isLoading
                ? const LoadingWidget()
                : _filteredContacts.isEmpty
                ? _buildEmptyState()
                : _buildContactsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search Bar
          TextField(
            onChanged: (value) {
              setState(() => _searchQuery = value);
              _applyFilters();
            },
            decoration: InputDecoration(
              hintText: 'Search by name, phone, or email...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Filter Row
          Row(
            children: [
              // Status Filter
              Expanded(
                child: _buildFilterDropdown(
                  'Status',
                  _selectedStatus,
                  _statusOptions.map((s) => _formatStatus(s)).toList(),
                      (value) {
                    setState(() {
                      _selectedStatus = _statusOptions[
                      _statusOptions.indexWhere(
                            (s) => _formatStatus(s) == value,
                      )];
                    });
                    _applyFilters();
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Employee Filter
              Expanded(
                child: _buildFilterDropdown(
                  'Employee',
                  _selectedEmployee == 'All' ? 'All' : _getEmployeeName(_selectedEmployee),
                  ['All', ..._employees.map((e) => e.name).toList()],
                      (value) {
                    setState(() {
                      if (value == 'All') {
                        _selectedEmployee = 'All';
                      } else {
                        final employee = _employees.firstWhere(
                              (e) => e.name == value,
                        );
                        _selectedEmployee = employee.id!;
                      }
                    });
                    _applyFilters();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(
      String label,
      String value,
      List<String> items,
      Function(String?) onChanged,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildStatsSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.background,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            'Total',
            _allContacts.length.toString(),
            AppColors.primary,
          ),
          _buildStatItem(
            'Filtered',
            _filteredContacts.length.toString(),
            AppColors.secondary,
          ),
          _buildStatItem(
            'Unassigned',
            _allContacts.where((c) => c.assignedTo == null).length.toString(),
            AppColors.warning,
          ),
          _buildStatItem(
            'Interested',
            _allContacts.where((c) => c.status == 'interested').length.toString(),
            AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.contacts_outlined,
            size: 100,
            color: AppColors.textLight,
          ),
          const SizedBox(height: 16),
          Text(
            'No Contacts Found',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty
                ? 'Upload contacts to get started'
                : 'Try adjusting your filters',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactsList() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredContacts.length,
        itemBuilder: (context, index) {
          final contact = _filteredContacts[index];
          return FadeInUp(
            delay: Duration(milliseconds: index * 50),
            child: _buildContactCard(contact),
          );
        },
      ),
    );
  }

  Widget _buildContactCard(ContactModel contact) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _navigateToDetail(contact),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _getStatusColor(contact.status).withOpacity(0.1),
                    child: Text(
                      contact.name[0].toUpperCase(),
                      style: TextStyle(
                        color: _getStatusColor(contact.status),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contact.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.phone_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              contact.phone,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(contact.status),
                ],
              ),
              const SizedBox(height: 12),

              // Info Row
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _buildInfoChip(
                    Icons.location_city_outlined,
                    '${contact.city}, ${contact.state}',
                  ),
                  if (contact.assignedToName != null)
                    _buildInfoChip(
                      Icons.person_outline,
                      contact.assignedToName!,
                    ),
                  if (contact.loanType != null)
                    _buildInfoChip(
                      Icons.account_balance_outlined,
                      _formatLoanType(contact.loanType!),
                    ),
                  _buildInfoChip(
                    Icons.phone_in_talk,
                    '${contact.totalCalls} calls',
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Added ${DateFormatter.formatTimeAgo(contact.createdAt)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textLight,
                    ),
                  ),
                  Row(
                    children: [
                      if (contact.assignedTo == null)
                        TextButton.icon(
                          onPressed: () => _showAssignDialog(contact),
                          icon: const Icon(Icons.person_add, size: 16),
                          label: const Text('Assign'),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                        ),
                      IconButton(
                        onPressed: () => _navigateToDetail(contact),
                        icon: const Icon(Icons.arrow_forward_ios, size: 16),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        _formatStatus(status),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _getStatusColor(status),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'interested':
        return AppColors.interested;
      case 'not_interested':
        return AppColors.notInterested;
      case 'no_answer':
        return AppColors.noAnswer;
      case 'callback_requested':
        return AppColors.callbackRequested;
      case 'wrong_number':
        return AppColors.wrongNumber;
      case 'rejected':
        return AppColors.rejected;
      case 'line_busy':
        return AppColors.lineBusy;
      case 'not_reachable':
        return AppColors.notReachable;
      case 'follow_up':
        return AppColors.followUp;
      default:
        return AppColors.textSecondary;
    }
  }

  String _formatStatus(String status) {
    return status
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatLoanType(String loanType) {
    return loanType
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _getEmployeeName(String employeeId) {
    try {
      return _employees.firstWhere((e) => e.id == employeeId).name;
    } catch (e) {
      return 'Unknown';
    }
  }

  void _navigateToDetail(ContactModel contact) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContactDetailScreen(contact: contact),
      ),
    ).then((_) => _loadData());
  }

  void _showAssignDialog(ContactModel contact) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Assign ${contact.name} to:'),
            const SizedBox(height: 16),
            ..._employees.map((employee) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(
                    employee.name[0].toUpperCase(),
                    style: const TextStyle(color: AppColors.primary),
                  ),
                ),
                title: Text(employee.name),
                subtitle: Text(employee.email),
                onTap: () async {
                  Navigator.pop(context);
                  await _assignContact(contact, employee);
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Future<void> _assignContact(ContactModel contact, UserModel employee) async {
    try {
      await _contactRepository.assignContact(
        contact.id!,
        employee.id!,
        employee.name,
      );
      _showSuccess('Contact assigned to ${employee.name}');
      _loadData();
    } catch (e) {
      _showError('Error assigning contact: $e');
    }
  }

  Future<void> _exportToExcel() async {
    try {
      setState(() => _isLoading = true);

      final filePath = await ExportService.exportContactsToExcel(_filteredContacts);

      setState(() => _isLoading = false);

      await ExportService.shareExcelFile(filePath, 'contacts_export.xlsx');

      _showSuccess('Contacts exported successfully');
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error exporting: $e');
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