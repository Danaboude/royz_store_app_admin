import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../theme/app_theme.dart';
import '../widgets/draweradmin.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn function

const SETTING_LABELS = {
  'phone': 'admin.phoneNumbers',
  'whatsapp': 'WhatsApp',
  'tech_support': 'Technical Support',
  'email': 'admin.companyEmail',
  'facebook': 'Facebook',
  'x': 'X (Twitter)',
  'instagram': 'Instagram',
};

class PhoneNumbersView extends StatefulWidget {
  @override
  State<PhoneNumbersView> createState() => _PhoneNumbersViewState();
}

class _PhoneNumbersViewState extends State<PhoneNumbersView> {
  Map<String, String> settings = {};
  bool loading = true;
  String error = '';
  String? editKey;
  String editValue = '';
  bool saving = false;
  
  // Validation states
  bool _isValueValid = true;
  String _validationError = '';
  
  // Validation functions
  bool _isValidPhoneNumber(String value) {
    if (value.isEmpty) return true; // Allow empty values
    // Basic phone number validation - allows international format
    final phoneRegex = RegExp(r'^[\+]?[0-9\s\-\(\)]{7,}$');
    return phoneRegex.hasMatch(value);
  }
  
  bool _isValidUrl(String value) {
    if (value.isEmpty) return true; // Allow empty values
    try {
      final uri = Uri.parse(value);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }
  
  bool _isValidEmail(String value) {
    if (value.isEmpty) return true; // Allow empty values
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(value);
  }
  
  void _validateValue(String key, String value) {
    setState(() {
      if (key == 'phone' || key == 'whatsapp' || key == 'tech_support') {
        if (value.isNotEmpty && !_isValidPhoneNumber(value)) {
          _isValueValid = false;
          _validationError = 'Please enter a valid phone number';
        } else {
          _isValueValid = true;
          _validationError = '';
        }
      } else if (key == 'email') {
        if (value.isNotEmpty && !_isValidEmail(value)) {
          _isValueValid = false;
          _validationError = 'Please enter a valid email address';
        } else {
          _isValueValid = true;
          _validationError = '';
        }
      } else if (key == 'facebook' || key == 'x' || key == 'instagram') {
        if (value.isNotEmpty && !_isValidUrl(value)) {
          _isValueValid = false;
          _validationError = 'Please enter a valid URL (http/https)';
        } else {
          _isValueValid = true;
          _validationError = '';
        }
      } else {
        _isValueValid = true;
        _validationError = '';
      }
    });
  }
  
  String _getHintText(String key) {
    switch (key) {
      case 'phone':
      case 'whatsapp':
      case 'tech_support':
        return 'Enter phone number (e.g., +1234567890)';
      case 'email':
        return 'Enter email address (e.g., info@example.com)';
      case 'facebook':
      case 'x':
      case 'instagram':
        return 'Enter URL (e.g., https://facebook.com/yourpage)';
      default:
        return 'Enter value';
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchSettings();
  }

  Future<void> _fetchSettings() async {
    setState(() {
      loading = true;
      error = '';
    });
    try {
      final data = await AdminService.getSiteSettings();
      setState(() {
        settings = Map<String, String>.from(data);
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Failed to fetch site settings';
        loading = false;
      });
    }
  }

  void _handleEdit(String key) {
    setState(() {
      editKey = key;
      editValue = settings[key] ?? '';
      _validateValue(key, editValue);
    });
  }

  Future<void> _handleSave() async {
    if (editKey == null) return;
    
    // Validate before saving
    if (!_isValueValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_validationError),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    setState(() {
      saving = true;
      error = '';
    });
    try {
      await AdminService.updateSiteSetting(editKey!, editValue);
      setState(() {
        settings[editKey!] = editValue;
        editKey = null;
        saving = false;
        _isValueValid = true;
        _validationError = '';
      });
    } catch (e) {
      setState(() {
        error = 'Failed to update setting';
        saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.lightTheme;
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Scaffold(
      drawer: AdminDrawer(),
      appBar: AppBar(
        title: Text(trWarn('admin.phoneNumbers')),
        backgroundColor: AppTheme.whiteColor,
        foregroundColor: AppTheme.primaryColor,
        elevation: 1,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _fetchSettings();
        },
        child: loading
            ? Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
            : error.isNotEmpty
                ? Center(child: Text(error, style: TextStyle(color: AppTheme.errorColor)))
                : ListView(
                  children: [
                    ...SETTING_LABELS.entries.map((entry) {
                      final key = entry.key;
                      final label = entry.value;
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        color: AppTheme.whiteColor,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(trWarn(label), style: theme.textTheme.titleMedium?.copyWith(color: AppTheme.darkColor)),
                                    const SizedBox(height: 4),
                                    editKey == key
                                        ? Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              TextField(
                                            autofocus: true,
                                            enabled: !saving,
                                            decoration: InputDecoration(
                                              isDense: true,
                                                  border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: _isValueValid ? AppTheme.darkColor.withOpacity(0.3) : AppTheme.errorColor),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: _isValueValid ? AppTheme.darkColor.withOpacity(0.3) : AppTheme.errorColor),
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                    borderSide: BorderSide(color: _isValueValid ? AppTheme.primaryColor : AppTheme.errorColor),
                                                  ),
                                                  errorText: _validationError.isNotEmpty ? _validationError : null,
                                                  errorStyle: TextStyle(color: AppTheme.errorColor, fontSize: 12),
                                                  hintText: _getHintText(key),
                                                ),
                                                onChanged: (v) {
                                                  setState(() => editValue = v);
                                                  _validateValue(key, v);
                                                },
                                            controller: TextEditingController.fromValue(
                                              TextEditingValue(
                                                text: editValue,
                                                selection: TextSelection.collapsed(offset: editValue.length),
                                              ),
                                            ),
                                              ),
                                            ],
                                          )
                                        : Text(
                                            settings[key]?.isNotEmpty == true
                                                ? settings[key]!
                                                : trWarn('admin.noDataAvailable'),
                                            style: TextStyle(
                                              color: settings[key]?.isNotEmpty == true
                                                  ? AppTheme.darkColor
                                                  : AppTheme.darkColor.withOpacity(0.7),
                                            ),
                                          ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              if (editKey == key)
                                Row(
                                  children: [
                                    ElevatedButton(
                                      onPressed: (saving || editValue == settings[key] || !_isValueValid) ? null : _handleSave,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primaryColor,
                                        foregroundColor: AppTheme.whiteColor,
                                      ),
                                      child: saving
                                          ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.whiteColor))
                                          : Text(trWarn('admin.save')),
                                    ),
                                    const SizedBox(width: 8),
                                    TextButton(
                                      onPressed: saving
                                          ? null
                                          : () => setState(() {
                                                editKey = null;
                                                _isValueValid = true;
                                                _validationError = '';
                                              }),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppTheme.primaryColor,
                                      ),
                                      child: Text(trWarn('admin.cancel')),
                                    ),
                                  ],
                                )
                              else
                                ElevatedButton(
                                  onPressed: () => _handleEdit(key),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryColor,
                                    foregroundColor: AppTheme.whiteColor,
                                  ),
                                  child: Text(trWarn('admin.edit')),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
    );
  }
} 