import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../widgets/draweradmin.dart';
import '../theme/app_theme.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn function

class RoleManagementView extends StatefulWidget {
  @override
  State<RoleManagementView> createState() => _RoleManagementViewState();
}

class _RoleManagementViewState extends State<RoleManagementView> {
  List<dynamic> users = [];
  List<dynamic> roles = [];
  int? selectedUserId;
  int? selectedRoleId;
  bool isLoading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() { isLoading = true; });
    try {
      // TODO: Replace with real user fetch
      users = [
        {'id': 1, 'name': 'User 1', 'role': 'Admin'},
        {'id': 2, 'name': 'User 2', 'role': 'Vendor'},
      ];
      roles = await AdminService.getRoles();
    } catch (e) {
      error = e.toString();
    } finally {
      setState(() { isLoading = false; });
    }
  }

  Future<void> _assignRole() async {
    if (selectedUserId == null || selectedRoleId == null) return;
    setState(() { isLoading = true; error = null; });
    try {
      await AdminService.assignRoleToUser(selectedUserId!, selectedRoleId!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Role assigned successfully.'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      _fetchData();
    } catch (e) {
      setState(() { error = e.toString(); });
    } finally {
      setState(() { isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AdminDrawer(),
      appBar: AppBar(
        title: Text(trWarn('admin.roleManagement')),
        backgroundColor: AppTheme.whiteColor,
        foregroundColor: AppTheme.primaryColor,
        elevation: 1,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (error != null) 
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.errorColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.errorColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: AppTheme.errorColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              error!,
                              style: TextStyle(color: AppTheme.errorColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Card(
                    color: AppTheme.whiteColor,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Role Assignment',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            value: selectedUserId,
                            hint: Text('Select User', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7))),
                            items: users.map((u) => DropdownMenuItem<int>(
                              value: u['id'] as int, 
                              child: Text(u['name'], style: TextStyle(color: AppTheme.darkColor))
                            )).toList(),
                            onChanged: (v) => setState(() => selectedUserId = v),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: AppTheme.darkColor.withOpacity(0.3)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: AppTheme.darkColor.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: AppTheme.primaryColor),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            value: selectedRoleId,
                            hint: Text('Select Role', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7))),
                            items: roles.map((r) => DropdownMenuItem<int>(
                              value: r['id'] as int, 
                              child: Text(r['name'], style: TextStyle(color: AppTheme.darkColor))
                            )).toList(),
                            onChanged: (v) => setState(() => selectedRoleId = v),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: AppTheme.darkColor.withOpacity(0.3)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: AppTheme.darkColor.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: AppTheme.primaryColor),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : _assignRole,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                foregroundColor: AppTheme.whiteColor,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: isLoading 
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.whiteColor,
                                    ),
                                  )
                                : Text('Assign Role'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
} 