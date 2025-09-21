import 'package:flutter/material.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn
import '../theme/app_theme.dart';
import '../widgets/draweradmin.dart';
import '../services/admin_service.dart';
import '../models/notification.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({Key? key}) : super(key: key);

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  String _selectedType = 'message';
  String _selectedTarget = 'all';
  int? _selectedUserId;
  int? _selectedRoleId;
  bool _isLoading = false;
  bool _isLoadingStats = false;
  String? _errorMessage;

  // Real data from API
  NotificationStats? _notificationStats;
  FCMTokenStats? _fcmStats;
  List<NotificationTypeCount> _notificationsByType = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadNotificationStats();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  // Load notification statistics from API
  Future<void> _loadNotificationStats() async {
    setState(() {
      _isLoadingStats = true;
      _errorMessage = null;
    });

    try {
      // Load notification stats
      final statsData = await AdminService.getNotificationStats();
      final fcmData = await AdminService.getFCMTokenStats();

      setState(() {
        _notificationStats = NotificationStats.fromJson(statsData);
        _fcmStats = FCMTokenStats.fromJson(fcmData);
        _notificationsByType = _notificationStats?.notificationsByType ?? [];
        _isLoadingStats = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = '${trWarn('notifications.failedToLoadStats')}: ${e.toString()}';
        _isLoadingStats = false;
      });
          }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(trWarn('admin.notifications')),
        backgroundColor: AppTheme.whiteColor,
        foregroundColor: AppTheme.primaryColor,
        elevation: 1,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppTheme.primaryColor),
            onPressed: _loadNotificationStats,
          ),
        ],
      ),
      drawer: AdminDrawer(),
      body: Column(
        children: [
          Container(
            color: AppTheme.whiteColor,
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.lightTheme.colorScheme.primary,
              unselectedLabelColor: AppTheme.darkColor.withOpacity(0.7),
              indicatorColor: AppTheme.lightTheme.colorScheme.primary,
              tabs: [
                Tab(
                  icon: Icon(Icons.dashboard),
                  text: trWarn('notifications.overview'),
                ),
                Tab(
                  icon: Icon(Icons.send),
                  text: trWarn('notifications.sendNotification'),
                ),
                Tab(
                  icon: Icon(Icons.analytics),
                  text: trWarn('notifications.statistics'),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildSendTab(),
                _buildStatsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    if (_isLoadingStats) {
      return Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
            SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.errorColor),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadNotificationStats,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.whiteColor,
              ),
              child: Text(trWarn('notifications.retry')),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          _buildStatsCards(),
          SizedBox(height: 24),
          if (_fcmStats != null) _buildFCMStats(),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    final stats = _notificationStats;
    if (stats == null) return SizedBox.shrink();

    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.4,
      children: [
        _buildStatCard(
          trWarn('notifications.totalNotifications'),
          stats.totalNotifications.toString(),
          Icons.notifications,
          AppTheme.infoColor,
        ),
        _buildStatCard(
          trWarn('notifications.unreadNotifications'),
          stats.unreadNotifications.toString(),
          Icons.mark_email_unread,
          AppTheme.warningColor,
        ),
        _buildStatCard(
          trWarn('notifications.recentNotifications'),
          stats.recentNotifications.toString(),
          Icons.access_time,
          AppTheme.successColor,
        ),
        _buildStatCard(
          trWarn('notifications.activeTokens'),
          stats.activeTokens.toString(),
          Icons.phone_android,
          AppTheme.primaryColor,
        ),
      ],
    );
  }

  Widget _buildFCMStats() {
    return Card(
      color: AppTheme.whiteColor,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              trWarn('notifications.fcmTokenStatistics'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkColor),
            ),
            SizedBox(height: 16),
            if (_fcmStats!.tokensByDevice.isNotEmpty) ...[
              Text('${trWarn('notifications.tokensByDeviceType')}:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkColor)),
              SizedBox(height: 8),
              ..._fcmStats!.tokensByDevice.map((device) => 
                ListTile(
                  leading: Icon(Icons.phone_android, color: AppTheme.primaryColor),
                  title: Text(device.deviceType, style: TextStyle(color: AppTheme.darkColor)),
                  trailing: Text(device.count.toString(), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                )
              ),
              SizedBox(height: 16),
            ],
            if (_fcmStats!.tokensByRole.isNotEmpty) ...[
              Text('${trWarn('notifications.tokensByRole')}:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkColor)),
              SizedBox(height: 8),
              ..._fcmStats!.tokensByRole.map((role) => 
                ListTile(
                  leading: Icon(Icons.person, color: AppTheme.primaryColor),
                  title: Text(_getRoleName(role.roleId), style: TextStyle(color: AppTheme.darkColor)),
                  trailing: Text(role.count.toString(), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                )
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getRoleName(int roleId) {
    switch (roleId) {
      case 1: return trWarn('notifications.roleAdmin');
      case 2: return trWarn('notifications.roleCustomer');
      case 3: return trWarn('notifications.roleVendorBasic');
      case 4: return trWarn('notifications.roleVendorPremium');
      case 5: return trWarn('notifications.roleVendorEnterprise');
      default: return 'Unknown';
    }
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 4,
      color: AppTheme.whiteColor,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            SizedBox(height: 2),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: AppTheme.darkColor.withOpacity(0.7)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSendTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: AppTheme.whiteColor,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trWarn('notifications.sendNewNotification'),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkColor,
                      ),
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: trWarn('notifications.title'),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return trWarn('notifications.fillRequiredFields');
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _bodyController,
                      decoration: InputDecoration(
                        labelText: trWarn('notifications.message'),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return trWarn('notifications.fillRequiredFields');
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedType,
                      decoration: InputDecoration(
                        labelText: trWarn('notifications.type'),
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'message',
                          child: Text(trWarn('notifications.typeMessage')),
                        ),
                        DropdownMenuItem(
                          value: 'order',
                          child: Text(trWarn('notifications.typeOrder')),
                        ),
                        DropdownMenuItem(
                          value: 'promotion',
                          child: Text(trWarn('notifications.typePromotion')),
                        ),
                        DropdownMenuItem(
                          value: 'delivery',
                          child: Text(trWarn('notifications.typeDelivery')),
                        ),
                        DropdownMenuItem(
                          value: 'system',
                          child: Text(trWarn('notifications.typeSystem')),
                        ),
                        DropdownMenuItem(
                          value: 'review',
                          child: Text(trWarn('notifications.typeReview')),
                        ),
                        DropdownMenuItem(
                          value: 'inventory',
                          child: Text(trWarn('notifications.typeInventory')),
                        ),
                        DropdownMenuItem(
                          value: 'reminder',
                          child: Text(trWarn('notifications.typeReminder')),
                        ),
                        DropdownMenuItem(
                          value: 'payment',
                          child: Text(trWarn('notifications.typePayment')),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedType = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            Card(
              color: AppTheme.whiteColor,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trWarn('notifications.target'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkColor,
                      ),
                    ),
                    SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedTarget,
                      decoration: InputDecoration(
                        labelText: trWarn('notifications.target'),
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text(trWarn('notifications.targetAllUsers')),
                        ),
                        DropdownMenuItem(
                          value: 'customers',
                          child: Text(trWarn('notifications.targetCustomers')),
                        ),
                        DropdownMenuItem(
                          value: 'vendors',
                          child: Text(trWarn('notifications.targetVendors')),
                        ),
                        DropdownMenuItem(
                          value: 'role',
                          child: Text(trWarn('notifications.targetRole')),
                        ),
                        DropdownMenuItem(
                          value: 'user',
                          child: Text(trWarn('notifications.targetUser')),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedTarget = value!;
                          _selectedUserId = null;
                          _selectedRoleId = null;
                        });
                      },
                    ),
                    if (_selectedTarget == 'role') ...[
                      SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        value: _selectedRoleId,
                        decoration: InputDecoration(
                          labelText: trWarn('notifications.selectRole'),
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 1,
                            child: Text(trWarn('notifications.roleAdmin')),
                          ),
                          DropdownMenuItem(
                            value: 2,
                            child: Text(trWarn('notifications.roleCustomer')),
                          ),
                          DropdownMenuItem(
                            value: 3,
                            child: Text(trWarn('notifications.roleVendorBasic')),
                          ),
                          DropdownMenuItem(
                            value: 4,
                            child: Text(trWarn('notifications.roleVendorPremium')),
                          ),
                          DropdownMenuItem(
                            value: 5,
                            child: Text(trWarn('notifications.roleVendorEnterprise')),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedRoleId = value;
                          });
                        },
                      ),
                    ],
                    if (_selectedTarget == 'user') ...[
                      SizedBox(height: 16),
                      TextFormField(
                        decoration: InputDecoration(
                          labelText: trWarn('notifications.userId'),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          setState(() {
                            _selectedUserId = int.tryParse(value);
                          });
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading
                  ? null
                  : () async {
                      if (_formKey.currentState!.validate()) {
                        setState(() {
                          _isLoading = true;
                        });
                        
                        try {
                          // Prepare notification data - SIMPLIFIED FORMAT
                          final notificationData = {
                            'title': _titleController.text,
                            'body': _bodyController.text,
                            'data': {
                              'type': _selectedType,
                            }
                          };

                          Map<String, dynamic> result;
                          
                          // Send notification based on target
                          switch (_selectedTarget) {
                            case 'all':
                              result = await AdminService.sendNotificationToAllUsers(notificationData);
                              break;
                            case 'customers':
                              result = await AdminService.sendNotificationToCustomers(notificationData);
                              break;
                            case 'vendors':
                              result = await AdminService.sendNotificationToVendors(notificationData);
                              break;
                            case 'role':
                              if (_selectedRoleId != null) {
                                result = await AdminService.sendNotificationToRole({
                                  ...notificationData,
                                  'roleId': _selectedRoleId,
                                });
                              } else {
                                throw Exception(trWarn('notifications.pleaseSelectRole'));
                              }
                              break;
                            case 'user':
                              if (_selectedUserId != null) {
                                result = await AdminService.sendNotificationToUser({
                                  ...notificationData,
                                  'userId': _selectedUserId,
                                });
                              } else {
                                throw Exception(trWarn('notifications.pleaseEnterUserId'));
                              }
                              break;
                            default:
                              throw Exception(trWarn('notifications.invalidTargetSelected'));
                          }

                          if (result['success'] == true) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(trWarn('notifications.notificationSentSuccessfully')),
                                backgroundColor: Colors.green,
                              ),
                            );
                            
                            // Clear form
                            _titleController.clear();
                            _bodyController.clear();
                            setState(() {
                              _selectedType = 'message';
                              _selectedTarget = 'all';
                              _selectedUserId = null;
                              _selectedRoleId = null;
                            });

                            // Reload stats to show updated data
                            _loadNotificationStats();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(result['error'] ?? trWarn('notifications.failedToSendNotification')),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${trWarn('notifications.error')}: ${e.toString()}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        } finally {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                foregroundColor: AppTheme.whiteColor,
                padding: EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.whiteColor,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(trWarn('notifications.sending')),
                      ],
                    )
                  : Text(trWarn('notifications.send')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsTab() {
    if (_isLoadingStats) {
      return Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
            SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.errorColor),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadNotificationStats,
              child: Text(trWarn('notifications.retry')),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
                      Card(
              color: AppTheme.whiteColor,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trWarn('notifications.notificationsByType'),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkColor),
                    ),
                  SizedBox(height: 16),
                  if (_notificationsByType.isEmpty)
                    Center(
                      child: Text(
                        trWarn('notifications.noNotificationData'),
                        style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7)),
                      ),
                    )
                  else
                    ..._notificationsByType.map((typeCount) => 
                      _buildNotificationTypeCard(
                        typeCount.type, 
                        typeCount.count, 
                        _getNotificationIcon(typeCount.type), 
                        _getNotificationColor(typeCount.type)
                      )
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationTypeCard(String type, int count, IconData icon, Color color) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      color: AppTheme.whiteColor,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(type.toUpperCase(), style: TextStyle(color: AppTheme.darkColor)),
        trailing: Text(
          count.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'order':
        return Icons.shopping_cart;
      case 'promotion':
        return Icons.local_offer;
      case 'message':
        return Icons.message;
      case 'delivery':
        return Icons.local_shipping;
      case 'system':
        return Icons.settings;
      case 'review':
        return Icons.star;
      case 'inventory':
        return Icons.inventory;
      case 'reminder':
        return Icons.schedule;
      case 'payment':
        return Icons.payment;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type.toLowerCase()) {
      case 'order':
        return AppTheme.infoColor;
      case 'promotion':
        return AppTheme.warningColor;
      case 'message':
        return AppTheme.successColor;
      case 'delivery':
        return AppTheme.primaryColor;
      case 'system':
        return AppTheme.darkColor.withOpacity(0.7);
              case 'review':
          return AppTheme.warningColor;
        case 'inventory':
          return AppTheme.errorColor;
        case 'reminder':
          return AppTheme.infoColor;
        case 'payment':
          return AppTheme.primaryColor;
      default:
        return AppTheme.infoColor;
    }
  }
}
