import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';
import '../../../business_logic/blocs/auth_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/repositories/contact_repository.dart';
import 'customer_detail_screen.dart';

class MyContactsScreen extends StatefulWidget {
  const MyContactsScreen({super.key});

  @override
  State<MyContactsScreen> createState() => _MyContactsScreenState();
}

class _MyContactsScreenState extends State<MyContactsScreen> {
  final ContactRepository _contactRepository = ContactRepository();
  List<ContactModel> _contacts = [];
  List<ContactModel> _filteredContacts = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedFilter = 'All';

  final List<String> _filterOptions = [
    'All',
    'Pending',
    'Interested',
    'Follow Up',
    'Callback',
  ];

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() => _isLoading = true);
    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        final contacts = await _contactRepository.getContactsByEmployee(
          authState.user.id!,
        );
        setState(() {
          _contacts = contacts;
          _filteredContacts = contacts;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error loading contacts: $e');
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredContacts = _contacts.where((contact) {
        // Search filter
        final matchesSearch = _searchQuery.isEmpty ||
            contact.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            contact.phone.contains(_searchQuery);

        // Status filter
        bool matchesStatus = true;
        if (_selectedFilter == 'Pending') {
          matchesStatus = contact.status == 'assigned' ||
              contact.status == 'unassigned';
        } else if (_selectedFilter == 'Interested') {
          matchesStatus = contact.status == 'interested';
        } else if (_selectedFilter == 'Follow Up') {
          matchesStatus = contact.status == 'follow_up';
        } else if (_selectedFilter == 'Callback') {
          matchesStatus = contact.status == 'callback_requested';
        }

        return matchesSearch && matchesStatus;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Contacts'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadContacts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter
          _buildSearchAndFilter(),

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

  Widget _buildSearchAndFilter() {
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
              hintText: 'Search contacts...',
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

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filterOptions.map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedFilter = filter);
                      _applyFilters();
                    },
                    backgroundColor: AppColors.background,
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    checkmarkColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary() {
    final pending = _contacts.where((c) =>
    c.status == 'assigned' || c.status == 'unassigned').length;
    final interested = _contacts.where((c) => c.status == 'interested').length;
    final followUp = _contacts.where((c) => c.status == 'follow_up').length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppColors.background,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total', _contacts.length, AppColors.primary),
          _buildStatItem('Pending', pending, AppColors.warning),
          _buildStatItem('Interested', interested, AppColors.success),
          _buildStatItem('Follow Up', followUp, AppColors.followUp),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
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
            _searchQuery.isEmpty ? 'No Contacts Assigned' : 'No Contacts Found',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty
                ? 'Contacts assigned to you will appear here'
                : 'Try adjusting your search or filters',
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
      onRefresh: _loadContacts,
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
              Row(
                children: [
                  // Avatar
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: _getStatusColor(contact.status).withOpacity(0.1),
                    child: Text(
                      contact.name[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _getStatusColor(contact.status),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Contact Info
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

                  // Call Button
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: () => _navigateToDetail(contact),
                      icon: const Icon(Icons.phone, color: Colors.white),
                      iconSize: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Additional Info
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _buildInfoChip(
                    Icons.location_city_outlined,
                    '${contact.city}, ${contact.state}',
                  ),
                  _buildInfoChip(
                    Icons.phone_in_talk,
                    '${contact.totalCalls} calls',
                  ),
                  if (contact.loanType != null)
                    _buildInfoChip(
                      Icons.account_balance_outlined,
                      _formatLoanType(contact.loanType!),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Status & Date Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(contact.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _formatStatus(contact.status),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _getStatusColor(contact.status),
                      ),
                    ),
                  ),
                  Text(
                    contact.lastCallDate != null
                        ? 'Last call ${DateFormatter.formatTimeAgo(contact.lastCallDate!)}'
                        : 'Not called yet',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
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

  void _navigateToDetail(ContactModel contact) async {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CustomerDetailScreen(
            contact: contact,
            employeeId: authState.user.id!,
            employeeName: authState.user.name,
          ),
        ),
      );

      if (result == true) {
        _loadContacts(); // Reload if changes were made
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }
}