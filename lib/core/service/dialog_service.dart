// lib/core/services/dialog_service.dart
import 'package:flutter/material.dart';

class DialogService {
  static final DialogService _instance = DialogService._internal();
  factory DialogService() => _instance;
  DialogService._internal();

  BuildContext? _context;
  bool _isDialogShowing = false;

  void setContext(BuildContext context) {
    _context = context;
  }

  void showSessionExpiredDialog() {
    if (_isDialogShowing) return;
    if (_context == null) return;

    _isDialogShowing = true;

    showDialog(
      context: _context!,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Session Expired'),
        content: const Text(
          'Your session has expired. Please login again to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _isDialogShowing = false;
              // Navigate to login screen and clear all routes
              Navigator.of(
                _context!,
              ).pushNamedAndRemoveUntil('/login', (route) => false);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  void clearContext() {
    _context = null;
  }
}
