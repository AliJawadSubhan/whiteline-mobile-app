import 'package:customerapp/core/api/auth_service.dart';
import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/screens/profile/change_phone_bottom_sheet.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/helper_functions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;

enum LoginType { google, apple, phone }

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _apiService = AuthService();

  LoginType _activeLoginType = LoginType.phone;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _hasChanges = false;
  bool _isSaving = false;
  String? _errorMessage;

  final FocusNode _nameFocusNode = FocusNode();
  bool _isNameFocused = false;
  final FocusNode _emailFocusNode = FocusNode();
  bool _isEmailFocused = false;

  String _originalName = '';
  String _originalEmail = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _setupListeners();
  }

  void _loadUserData() {
    final prefs = PrefsManager();
    _originalName = prefs.getUserName();
    _originalEmail = prefs.getUserEmail();

    _nameController.text = _originalName;
    _emailController.text = _originalEmail;
    _phoneController.text = HelperFunctions.formatPhoneNumber(
      prefs.getUserPhone(),
    );
  }

  void _setupListeners() {
    _nameFocusNode.addListener(() {
      setState(() => _isNameFocused = _nameFocusNode.hasFocus);
    });
    _emailFocusNode.addListener(() {
      setState(() => _isEmailFocused = _emailFocusNode.hasFocus);
    });

    _nameController.addListener(_checkChanges);
    _emailController.addListener(_checkChanges);
    _phoneController.addListener(_checkChanges);
  }

  void _checkChanges() {
    final currentName = _nameController.text.trim();
    final currentEmail = _emailController.text.trim();

    setState(() {
      _hasChanges =
          currentName != _originalName || currentEmail != _originalEmail;
      if (_errorMessage != null) _errorMessage = null;
    });
  }

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: Text('profile'.tr()),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GestureDetector(
                onTap: (_hasChanges && !_isSaving) ? _saveProfile : null,
                child: Text(
                  _isSaving ? 'saving'.tr() : 'profile_save'.tr(),
                  style: TextStyle(
                    color: (_hasChanges && !_isSaving)
                        ? const Color(0xFF11A0B3)
                        : const Color(0xFF868787),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        _buildAvatar(),
                        const SizedBox(height: 32),
                        _buildFormFields(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
                // _buildAccountLink(),
                // const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Center(
      child: Container(
        width: 100,
        height: 100,
        decoration: const BoxDecoration(
          color: Color(0xFFE4E8EB),
          shape: BoxShape.circle,
          image: DecorationImage(
            image: AssetImage('assets/images/default-avatar.jpg'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildFormFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel('full_name'.tr()),
        const SizedBox(height: 8),
        _buildTextField(
          controller: _nameController,
          hintText: 'profile_name_example'.tr(),
          focusNode: _nameFocusNode,
          isFocused: _isNameFocused,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 20),
        _buildFieldLabel('email'.tr()),
        const SizedBox(height: 8),
        _buildTextField(
          controller: _emailController,
          hintText: 'hint_email_example'.tr(),
          readOnly: _activeLoginType != LoginType.phone,
          focusNode: _emailFocusNode,
          isFocused: _isEmailFocused,
        ),
        const SizedBox(height: 20),
        // if (_activeLoginType != LoginType.phone) ...[
        _buildFieldLabel('phone_number'.tr()),
        const SizedBox(height: 8),
        _buildPhoneField(),
        const SizedBox(height: 20),
      ],
      // ],
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF20272A),
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    bool readOnly = false,
    FocusNode? focusNode,
    bool isFocused = false,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      readOnly: readOnly,
      textCapitalization: textCapitalization,
      style: const TextStyle(color: Color(0xFF20272A), fontSize: 15),
      decoration: InputDecoration(
        hintText: hintText,
        suffixIcon: (!readOnly && isFocused)
            ? IconButton(
                onPressed: () {
                  controller.clear();
                  _checkChanges();
                },
                icon: Icon(Icons.close, color: Colors.grey.shade400),
              )
            : null,
      ),
    );
  }

  Widget _buildPhoneField() {
    final isEmpty = _phoneController.text.trim().isEmpty;

    return TextField(
      controller: _phoneController,
      readOnly: true,
      onTap: isEmpty ? _changePhoneNumber : null,
      keyboardType: TextInputType.phone,
      style: const TextStyle(color: Color(0xFF20272A), fontSize: 15),
      decoration: InputDecoration(
        hintText: isEmpty ? 'hint_phone_optional'.tr() : null,
        suffixIcon: isEmpty
            ? null
            : GestureDetector(
                onTap: _changePhoneNumber,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Text(
                        'change'.tr(),
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildAccountLink() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'account_link'.tr(),
          style: const TextStyle(
            color: Color(0xFF20272A),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _getAccountLinkSubtitle(),
          style: const TextStyle(
            color: Color(0xFF868787),
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: _buildAccountInfo(),
        ),
      ],
    );
  }

  Widget _buildAccountInfo() {
    switch (_activeLoginType) {
      case LoginType.google:
        return Row(
          children: [
            Image.asset('assets/icons/google.png', width: 24, height: 24),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'google'.tr(),
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  PrefsManager().getUserEmail(),
                  style: const TextStyle(
                    color: Color(0xFF868787),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        );

      case LoginType.apple:
        return Row(
          children: [
            Image.asset('assets/icons/apple.png', width: 24, height: 24),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'apple_id'.tr(),
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  PrefsManager().getUserEmail(),
                  style: const TextStyle(
                    color: Color(0xFF868787),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        );

      case LoginType.phone:
        return Row(
          children: [
            const Icon(Icons.phone, color: Color(0xFF868787), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Directionality(
                textDirection: ui.TextDirection.ltr,
                child: Text(
                  HelperFunctions.formatPhoneNumber(
                    PrefsManager().getUserPhone(),
                  ),
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _changePhoneNumber,
              child: Text(
                'change'.tr(),
                style: const TextStyle(
                  color: Color(0xFF11A0B3),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
    }
  }

  String _getAccountLinkSubtitle() {
    switch (_activeLoginType) {
      case LoginType.google:
        return 'account_link_google'.tr();
      case LoginType.apple:
        return 'account_link_apple'.tr();
      case LoginType.phone:
        return 'account_link_phone'.tr();
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();

    if (name.isEmpty) {
      setState(() => _errorMessage = 'error_enter_full_name'.tr());
      return;
    }
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      setState(() => _errorMessage = 'error_invalid_email'.tr());
      return;
    }
    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await _apiService.updateProfile(
        fullName: name,
        email: email,
        preferredLanguage: context.locale.languageCode,
      );

      if (!mounted) return;

      _originalName = name;
      _originalEmail = email;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('profile_updated_success_msg'.tr()),
          duration: const Duration(seconds: 2),
        ),
      );

      setState(() {
        _hasChanges = false;
        _isSaving = false;
      });
    } catch (e) {
      if (!mounted) return;
      final err = _handleError(e);
      setState(() {
        _isSaving = false;
        _errorMessage = tr(
          'error_failed_update_profile_with',
          namedArgs: {'error': err},
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorMessage!), backgroundColor: Colors.red),
      );
    }
  }

  String _handleError(dynamic error) {
    if (error is String) return error;
    if (error is Exception) {
      return error.toString().replaceAll('Exception: ', '');
    }
    return 'please_try_again_later'.tr();
  }

  void _changePhoneNumber() {
    ChangePhoneBottomSheet.show(context, _phoneController.text).then((
      newPhone,
    ) {
      if (!mounted) return;
      setState(() {});
      if (newPhone != null) {
        setState(() => _phoneController.text = newPhone);
      }
    });
  }
}
