import 'package:customerapp/core/api/auth_service.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/auth/login_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/widgets/cancel_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../../utils/app_theme.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final AuthService _authService = AuthService();

  String? _selectedReasonKey;
  bool _understandChecked = false;
  bool _isDeleting = false;
  String? _errorMessage;

  /// Internal keys, never displayed — the .tr() happens in the widget.
  final List<String> _reasonKeys = const [
    'delete_account_no_longer_need',
    'delete_account_app_difficult',
    'delete_account_other',
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: Text('delete_account'.tr())),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              const HeroIcon(
                HeroIcons.trash,
                color: Color(0xFFB85450),
                size: 28,
              ),
              const SizedBox(height: 20),

              Text(
                'delete_account_confirm_title'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.black,
                  letterSpacing: 0.3,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'delete_permanent_note'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: AppTheme.greyStart,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),

              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'why_are_you_leaving'.tr(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.black.withOpacity(0.8),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              ..._reasonKeys.map((key) => _buildReasonOption(key)),
              const SizedBox(height: 24),

              GestureDetector(
                onTap: () =>
                    setState(() => _understandChecked = !_understandChecked),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDECEC).withOpacity(0.4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          value: _understandChecked,
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _understandChecked = v);
                            }
                          },
                          activeColor: AppTheme.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          side: const BorderSide(
                            color: AppTheme.red,
                            width: 1.5,
                          ),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'delete_understand_permanent'.tr(),
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: AppTheme.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              CancelButton(
                title: _isDeleting
                    ? 'delete_account_deleting'.tr()
                    : 'delete_account'.tr(),
                onPressed: () {
                  if (_selectedReasonKey == null && !_understandChecked) {
                    _showSnack(
                      'delete_account_error_select_reason_and_confirm'.tr(),
                    );
                  } else if (_selectedReasonKey == null) {
                    _showSnack('delete_account_error_select_reason'.tr());
                  } else if (!_understandChecked) {
                    _showSnack('delete_account_error_confirm_understand'.tr());
                  } else {
                    _showConfirmDeleteSheet(context);
                  }
                },
              ),
              const SizedBox(height: 12),

              AppButton.outlined(
                text: 'delete_account_keep'.tr(),
                onPressed: _isDeleting ? null : () => Navigator.pop(context),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Widget _buildReasonOption(String reasonKey) {
    final isSelected = _selectedReasonKey == reasonKey;

    return GestureDetector(
      onTap: () => setState(() => _selectedReasonKey = reasonKey),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppTheme.offWhite,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppTheme.red
                      : AppTheme.greyStart.withOpacity(0.4),
                  width: 1.5,
                ),
                color: isSelected ? AppTheme.red : Colors.transparent,
              ),
              child: isSelected
                  ? const Center(
                      child: Icon(Icons.check, size: 12, color: Colors.white),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Text(
              reasonKey.tr(),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isSelected ? AppTheme.black : AppTheme.greyStart,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConfirmDeleteSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: !_isDeleting,
      enableDrag: !_isDeleting,
      builder: (sheetContext) =>
          ConfirmDeleteSheet(onDelete: _deleteAccount, isDeleting: _isDeleting),
    );
  }

  Future<void> _deleteAccount() async {
    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      await _authService.deleteAccount();
      if (!mounted) return;

      Navigator.pop(context); // close sheet
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('delete_account_success_msg'.tr()),
          backgroundColor: Colors.red,
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (builder) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorMessage = _parseErrorMessage(e);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage ?? 'delete_account_failed_msg'.tr()),
          backgroundColor: Colors.red,
        ),
      );
      Navigator.pop(context);
    }
  }

  String _parseErrorMessage(dynamic error) {
    String message = 'error_failed_delete_account_later'.tr();

    try {
      if (error is String) {
        if (error.contains('not found')) {
          message = 'error_account_not_found'.tr();
        } else if (error.contains('unauthorized')) {
          message = 'error_session_expired'.tr();
        } else {
          message = error;
        }
      } else if (error is Exception) {
        final errorString = error.toString();
        if (errorString.contains('not found')) {
          message = 'error_account_not_found'.tr();
        } else if (errorString.contains('unauthorized')) {
          message = 'error_session_expired'.tr();
        } else {
          message = errorString.replaceAll('Exception: ', '');
        }
      }
    } catch (_) {
      if (error is Exception) {
        message = error.toString().replaceAll('Exception: ', '');
      }
    }

    return message;
  }
}

// ─── Confirm Delete Bottom Sheet ────────────────────────────────────────────────

class ConfirmDeleteSheet extends StatelessWidget {
  final VoidCallback onDelete;
  final bool isDeleting;

  const ConfirmDeleteSheet({
    super.key,
    required this.onDelete,
    this.isDeleting = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.greyStart.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const HeroIcon(
                HeroIcons.trash,
                color: Color(0xFFB85450),
                size: 28,
              ),
              const SizedBox(height: 20),
              Text(
                'delete_account_confirm_sheet_title'.tr(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.black,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'delete_permanent_note'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: AppTheme.greyStart,
                ),
              ),
              const SizedBox(height: 28),

              AppButton(
                text: isDeleting
                    ? 'delete_account_deleting'.tr()
                    : 'delete_account_yes_delete'.tr(),
                onPressed: isDeleting ? null : onDelete,
              ),
              const SizedBox(height: 12),

              AppButton.outlined(
                text: 'delete_account_keep'.tr(),
                onPressed: isDeleting ? null : () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
