import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../viewmodels/users_cubit.dart';
import '../models/user.dart';
import '../widgets/draweradmin.dart';
import '../theme/app_theme.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn function

class UsersView extends StatelessWidget {
  const UsersView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UsersCubit()..loadUsers(),
      child: _UsersPage(),
    );
  }
}

class _UsersPage extends StatefulWidget {
  const _UsersPage();
  @override
  State<_UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<_UsersPage> {
  final TextEditingController _searchController = TextEditingController();
  User? _selectedUser;
  bool _showEdit = false;
  bool _showDelete = false;

  @override
  Widget build(BuildContext context) {
    final t = trWarn;
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      drawer: AdminDrawer(),
      appBar: AppBar(
        title: Text(t('admin.users')),
        backgroundColor: AppTheme.whiteColor,
        foregroundColor: AppTheme.primaryColor,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Search Row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (value) {
                      context.read<UsersCubit>().searchUsers(value);
                    },
                    decoration: InputDecoration(
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppTheme.primaryColor,
                      ),
                      hintText: t('admin.searchUsers'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    context.read<UsersCubit>().searchUsers(
                      _searchController.text,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: AppTheme.whiteColor,
                  ),
                  child: Text(t('admin.search')),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Main content
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  context.read<UsersCubit>().loadUsers();
                },
                child: BlocBuilder<UsersCubit, UsersState>(
                  builder: (context, state) {
                    if (state is UsersLoading) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryColor,
                        ),
                      );
                    } else if (state is UsersError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppTheme.errorColor,
                              size: 48,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              t('admin.errorLoadingUsers'),
                              style: TextStyle(color: AppTheme.errorColor),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.message,
                              style: TextStyle(color: AppTheme.errorColor),
                            ),
                          ],
                        ),
                      );
                    } else if (state is UsersLoaded) {
                      if (state.users.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inbox,
                                color: AppTheme.darkColor.withOpacity(0.4),
                                size: 64,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                t('admin.noUsersFound'),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: AppTheme.darkColor.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: [
                          // Scrollable list or table
                          Expanded(
                            child: isMobile
                                ? ListView.separated(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    itemCount: state.users.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      final user = state.users[index];
                                      return _UserCard(
                                        user: user,
                                        isMobile: isMobile,
                                        onEdit: () {
                                          showDialog(
                                            context: context,
                                            builder: (_) => _UserEditDialog(
                                              user: user,
                                              onClose: () {},
                                              onSave: (data) async {
                                                await context
                                                    .read<UsersCubit>()
                                                    .updateUser(
                                                      user.userId,
                                                      data,
                                                    );
                                              },
                                            ),
                                          );
                                        },
                                        onDelete: () {
                                          showDialog(
                                            context: context,
                                            builder: (_) => _UserDeleteDialog(
                                              user: user,
                                              onClose: () {},
                                              onConfirm: () async {
                                                await context
                                                    .read<UsersCubit>()
                                                    .deleteUser(user.userId);
                                              },
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  )
                                : SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: DataTable(
                                      columns: [
                                        DataColumn(
                                          label: Text(
                                            t('admin.name'),
                                            style: TextStyle(
                                              color: AppTheme.primaryColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            t('admin.email'),
                                            style: TextStyle(
                                              color: AppTheme.primaryColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            t('admin.role'),
                                            style: TextStyle(
                                              color: AppTheme.primaryColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            t('admin.actions'),
                                            style: TextStyle(
                                              color: AppTheme.primaryColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                      rows: state.users.map((user) {
                                        return DataRow(
                                          cells: [
                                            DataCell(
                                              Text(
                                                user.name,
                                                style: TextStyle(
                                                  color: AppTheme.darkColor,
                                                ),
                                              ),
                                            ),
                                            DataCell(
                                              Text(
                                                user.email,
                                                style: TextStyle(
                                                  color: AppTheme.darkColor,
                                                ),
                                              ),
                                            ),
                                            DataCell(
                                              Text(
                                                user.roleName,
                                                style: TextStyle(
                                                  color: AppTheme.darkColor,
                                                ),
                                              ),
                                            ),
                                            DataCell(
                                              Row(
                                                children: [
                                                  IconButton(
                                                    icon: Icon(
                                                      Icons.edit,
                                                      color:
                                                          AppTheme.primaryColor,
                                                    ),
                                                    tooltip: t('admin.edit'),
                                                    onPressed: () {
                                                      showDialog(
                                                        context: context,
                                                        builder: (_) =>
                                                            _UserEditDialog(
                                                              user: user,
                                                              onClose: () {},
                                                              onSave: (data) async {
                                                                await context
                                                                    .read<
                                                                      UsersCubit
                                                                    >()
                                                                    .updateUser(
                                                                      user.userId,
                                                                      data,
                                                                    );
                                                              },
                                                            ),
                                                      );
                                                    },
                                                  ),
                                                  IconButton(
                                                    icon: Icon(
                                                      Icons.delete,
                                                      color:
                                                          AppTheme.errorColor,
                                                    ),
                                                    tooltip: t('admin.delete'),
                                                    onPressed: () {
                                                      showDialog(
                                                        context: context,
                                                        builder: (_) =>
                                                            _UserDeleteDialog(
                                                              user: user,
                                                              onClose: () {},
                                                              onConfirm: () async {
                                                                await context
                                                                    .read<
                                                                      UsersCubit
                                                                    >()
                                                                    .deleteUser(
                                                                      user.userId,
                                                                    );
                                                              },
                                                            ),
                                                      );
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        );
                                      }).toList(),
                                    ),
                                  ),
                          ),

                          // Pagination
                          if (state.totalPages > 1)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      Icons.chevron_left,
                                      color: AppTheme.primaryColor,
                                    ),
                                    onPressed: state.currentPage > 1
                                        ? () => context
                                              .read<UsersCubit>()
                                              .goToPage(state.currentPage - 1)
                                        : null,
                                  ),
                                  Text(
                                    '${state.currentPage} / ${state.totalPages}',
                                    style: TextStyle(color: AppTheme.darkColor),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.chevron_right,
                                      color: AppTheme.primaryColor,
                                    ),
                                    onPressed:
                                        state.currentPage < state.totalPages
                                        ? () => context
                                              .read<UsersCubit>()
                                              .goToPage(state.currentPage + 1)
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final User user;
  final bool isMobile;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _UserCard({
    required this.user,
    required this.isMobile,
    required this.onEdit,
    required this.onDelete,
  });
  @override
  Widget build(BuildContext context) {
    final t = (String key) => key.tr();
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(radius: isMobile ? 22 : 28, child: Icon(Icons.person)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(user.email, style: theme.textTheme.bodySmall),
                  Text(
                    '${t('admin.role')}: ${user.roleName}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: t('admin.edit'),
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  tooltip: t('admin.delete'),
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UserEditDialog extends StatefulWidget {
  final User user;
  final VoidCallback onClose;
  final ValueChanged<Map<String, dynamic>> onSave;
  const _UserEditDialog({
    required this.user,
    required this.onClose,
    required this.onSave,
  });
  @override
  State<_UserEditDialog> createState() => _UserEditDialogState();
}

class _UserEditDialogState extends State<_UserEditDialog> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _phoneController = TextEditingController(text: widget.user.phone);
    _addressController = TextEditingController(text: widget.user.address);
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = (String key) => key.tr();
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isMobile ? double.infinity : 500,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t('admin.edit'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF2C2C54),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    widget.onClose;
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: t('admin.name'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: t('admin.email'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: t('admin.phone'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _addressController,
                      decoration: InputDecoration(
                        labelText: t('admin.address'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    widget.onClose;
                    Navigator.of(context).pop();
                  },
                  child: Text(t('common.cancel')),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isSaving
                      ? null
                      : () async {
                          setState(() => _isSaving = true);
                          widget.onSave({
                            'name': _nameController.text,
                            'email': _emailController.text,
                            'phone': _phoneController.text,
                            'address': _addressController.text,
                          });
                          setState(() => _isSaving = false);
                          Navigator.of(context).pop();
                        },
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(t('admin.saveChanges')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UserDeleteDialog extends StatelessWidget {
  final User user;
  final VoidCallback onClose;
  final VoidCallback onConfirm;
  const _UserDeleteDialog({
    required this.user,
    required this.onClose,
    required this.onConfirm,
  });
  @override
  Widget build(BuildContext context) {
    final t = (String key) => key.tr();
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isMobile ? double.infinity : 400,
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t('admin.delete'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.red,
                  ),
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: onClose),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${t('admin.confirmDeleteUser')}\n${user.name}',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: onClose, child: Text(t('common.cancel'))),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: onConfirm,
                  child: Text(t('admin.delete')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
