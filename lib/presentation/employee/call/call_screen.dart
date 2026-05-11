import 'dart:async';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/models/call_model.dart';
import '../forms/loan_type_selection_screen.dart';

class CallScreen extends StatefulWidget {
  final ContactModel contact;
  final String employeeId;
  final String employeeName;

  const CallScreen({
    super.key,
    required this.contact,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  Timer? _callTimer;
  int _callDuration = 0;
  bool _isCallActive = false;
  bool _isCallEnded = false;
  String? _selectedStatus;
  final _notesController = TextEditingController();

  final List<Map<String, dynamic>> _statusOptions = [
    {
      'value': 'interested',
      'label': 'Interested',
      'icon': Icons.thumb_up,
      'color': AppColors.interested
    },
    {
      'value': 'not_interested',
      'label': 'Not Interested',
      'icon': Icons.thumb_down,
      'color': AppColors.notInterested
    },
    {
      'value': 'no_answer',
      'label': 'No Answer',
      'icon': Icons.phone_missed,
      'color': AppColors.noAnswer
    },
    {
      'value': 'callback_requested',
      'label': 'Callback Requested',
      'icon': Icons.phone_callback,
      'color': AppColors.callbackRequested
    },
    {
      'value': 'wrong_number',
      'label': 'Wrong Number',
      'icon': Icons.error_outline,
      'color': AppColors.wrongNumber
    },
    {
      'value': 'rejected',
      'label': 'Rejected',
      'icon': Icons.cancel,
      'color': AppColors.rejected
    },
    {
      'value': 'line_busy',
      'label': 'Line Busy',
      'icon': Icons.phone_locked,
      'color': AppColors.lineBusy
    },
    {
      'value': 'not_reachable',
      'label': 'Not Reachable',
      'icon': Icons.phone_disabled,
      'color': AppColors.notReachable
    },
    {
      'value': 'follow_up',
      'label': 'Follow Up',
      'icon': Icons.event_repeat,
      'color': AppColors.followUp
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    // Auto-start call
    _startCall();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _callTimer?.cancel();
    _notesController.dispose();
    super.dispose();
  }

  void _startCall() {
    setState(() => _isCallActive = true);

    // Make actual phone call
    _makePhoneCall(widget.contact.phone);

    // Start timer
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _callDuration++);
      }
    });
  }

  Future<void> _makePhoneCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _endCall() {
    setState(() {
      _isCallActive = false;
      _isCallEnded = true;
    });
    _callTimer?.cancel();
    _pulseController.stop();
  }

  Future<void> _saveCallAndProceed() async {
    if (_selectedStatus == null) {
      _showError('Please select a call status');
      return;
    }

    try {
      // Save call record
      final call = CallModel(
        contactId: widget.contact.id!,
        contactName: widget.contact.name,
        contactPhone: widget.contact.phone,
        employeeId: widget.employeeId,
        employeeName: widget.employeeName,
        duration: _callDuration,
        status: _selectedStatus!,
        notes: _notesController.text.trim(),
        callDate: DateTime.now(),
      );

      await FirebaseFirestore.instance.collection('calls').add(call.toMap());

      // Update contact
      await FirebaseFirestore.instance
          .collection('contacts')
          .doc(widget.contact.id)
          .update({
        'status': _selectedStatus,
        'lastCallDate': FieldValue.serverTimestamp(),
        'totalCalls': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // If interested, navigate to loan type selection
      if (_selectedStatus == 'interested') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => LoanTypeSelectionScreen(
              contact: widget.contact,
              employeeId: widget.employeeId,
              employeeName: widget.employeeName,
            ),
          ),
        );
      } else {
        Navigator.pop(context, true);
        _showSuccess('Call record saved successfully');
      }
    } catch (e) {
      _showError('Error saving call: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: _isCallActive
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                )
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.grey[300]!, Colors.grey[400]!],
                ),
        ),
        child: SafeArea(
          child: _isCallEnded ? _buildCallEndedView() : _buildActiveCallView(),
        ),
      ),
    );
  }

  Widget _buildActiveCallView() {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              Text(
                _isCallActive ? 'Call in Progress' : 'Connecting...',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ),

        const Spacer(),

        // Contact Avatar with Pulse Animation
        FadeInDown(
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: 1.0 + (_pulseController.value * 0.1),
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: _isCallActive ? 20 : 0,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      widget.contact.name[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 60,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        // Contact Name
        FadeInUp(
          child: Text(
            widget.contact.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Phone Number
        FadeInUp(
          delay: const Duration(milliseconds: 100),
          child: Text(
            widget.contact.phone,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 18,
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Call Duration
        FadeInUp(
          delay: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              DateFormatter.formatCallDuration(_callDuration),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),

        const Spacer(),

        // End Call Button
        FadeInUp(
          delay: const Duration(milliseconds: 300),
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: FloatingActionButton.extended(
              onPressed: _endCall,
              backgroundColor: AppColors.error,
              icon: const Icon(Icons.call_end, size: 28),
              label: const Text(
                'End Call',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCallEndedView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
// Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
              const Text(
                'Call Summary',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 20),

          // Call Info Card
          FadeInDown(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text(
                      widget.contact.name[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.contact.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.contact.phone,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Duration: ${DateFormatter.formatCallDuration(_callDuration)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Status Selection
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: const Text(
              'Call Status',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Status Grid
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _statusOptions.length,
              itemBuilder: (context, index) {
                final option = _statusOptions[index];
                final isSelected = _selectedStatus == option['value'];
                return InkWell(
                  onTap: () =>
                      setState(() => _selectedStatus = option['value']),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? option['color'] : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? option['color'] : AppColors.border,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          option['icon'],
                          color: isSelected ? Colors.white : option['color'],
                          size: 28,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          option['label'],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // Notes Section
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Call Notes (Optional)',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Add notes about the conversation...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Submit Button
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: CustomButton(
              text: 'Save & Continue',
              onPressed: _saveCallAndProceed,
              icon: Icons.check,
              backgroundColor: Colors.white,
              textColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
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
