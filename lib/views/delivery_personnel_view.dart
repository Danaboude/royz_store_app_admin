import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../viewmodels/delivery_personnel_cubit.dart';
import '../models/delivery_personnel.dart';
import '../theme/app_theme.dart';
import 'package:flutter/services.dart';
import '../widgets/draweradmin.dart';
import 'package:dio/dio.dart';
import '../services/delivery_service.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn

class DeliveryPersonnelView extends StatefulWidget {
  @override
  State<DeliveryPersonnelView> createState() => _DeliveryPersonnelViewState();
}

class _DeliveryPersonnelViewState extends State<DeliveryPersonnelView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _showDialog = false;
  DeliveryPersonnel? _editPersonnel;
  bool _showDeleteDialog = false;
  DeliveryPersonnel? _deletePersonnel;
  bool _showEarningsDialog = false;
  DeliveryPersonnel? _earningsPersonnel;
  Map<String, dynamic>? _earningsData;
  bool _earningsLoading = false;

  // Assignments tab state
  List<Map<String, dynamic>> _unassignedOrders = [];
  List<Map<String, dynamic>> _availablePersonnel = [];
  Map<int, int?> _selectedPersonnel = {};
  Map<int, String> _notes = {};
  bool _assignmentsLoading = false;
  String _assignmentsError = '';

  @override
  void initState() {
    super.initState();
    _fetchZones();
    _tabController = TabController(length: 2, vsync: this);
    _fetchAssignmentsData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openAdd() {
    setState(() {
      _editPersonnel = null;
      _showDialog = true;
    });
  }

  void _openEdit(DeliveryPersonnel personnel) {
    setState(() {
      _editPersonnel = personnel;
      _showDialog = true;
    });
  }

  void _closeDialog() {
    setState(() {
      _showDialog = false;
      _editPersonnel = null;
    });
  }

  void _confirmDelete(DeliveryPersonnel personnel) {
    setState(() {
      _deletePersonnel = personnel;
      _showDeleteDialog = true;
    });
  }

  void _closeDeleteDialog() {
    setState(() {
      _showDeleteDialog = false;
      _deletePersonnel = null;
    });
  }

  

  void _closeEarningsDialog() {
    setState(() {
      _earningsPersonnel = null;
      _earningsData = null;
    });
  }

  void _copyLoginLink() {
    final link = 'https://royzstore.com/delivery-signin';
    Clipboard.setData(ClipboardData(text: link));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(trWarn('delivery.loginLinkCopied'))),
    );
  }

  // Add a helper to fetch today's earnings for each personnel
  Future<String> _getTodayEarnings(BuildContext context, int deliveryId) async {
    final cubit = BlocProvider.of<DeliveryPersonnelCubit>(context);
    final data = await cubit.loadEarnings(deliveryId);
    return data?['today_earnings']?.toString() ?? '--';
  }

  Future<void> _fetchAssignmentsData() async {
    setState(() { _assignmentsLoading = true; _assignmentsError = ''; });
    try {
      final orders = await DeliveryService.getUnassignedOrders();
      final personnel = await DeliveryService.getAvailableDeliveryPersonnel();
      setState(() {
        _unassignedOrders = orders;
        _availablePersonnel = personnel;
        _assignmentsLoading = false;
      });
    } catch (e) {
      setState(() {
        _assignmentsLoading = false;
        _assignmentsError = e.toString();
      });
    }
  }

  Future<void> _assignOrder(int orderId) async {
    final personnelId = _selectedPersonnel[orderId];
    final note = _notes[orderId];
    if (personnelId == null) return;
    setState(() { _assignmentsLoading = true; });
    try {
            await DeliveryService.assignOrderToDelivery(orderId, personnelId, notes: note);
      await _fetchAssignmentsData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(trWarn('delivery.assignmentsSuccess'))),
      );
    } catch (e) {
      setState(() { _assignmentsLoading = false; });
            String errorMessage = trWarn('delivery.assignmentsError');
      
      // Provide more specific error messages
      if (e.toString().contains('401')) {
        errorMessage = 'Authentication failed. Please login again.';
      } else if (e.toString().contains('403')) {
        errorMessage = 'Access denied. Admin privileges required.';
      } else if (e.toString().contains('404')) {
        errorMessage = 'Order or delivery personnel not found.';
      } else if (e.toString().contains('400')) {
        errorMessage = 'Invalid request. Please check the data.';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }

  Widget _assignmentsTab(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _fetchAssignmentsData,
      child: _assignmentsLoading
          ? const Center(child: CircularProgressIndicator())
          : _assignmentsError.isNotEmpty
              ? Center(child: Text(_assignmentsError, style: const TextStyle(color: Colors.red)))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(trWarn('delivery.assignments'), style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    if (_unassignedOrders.isEmpty)
                      Center(child: Text(trWarn('delivery.noUnassignedOrders'))),
                    ..._unassignedOrders.map((order) => Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(' #${order['order_id']} - ${order['customer_name'] ?? order['customer_id']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text('${trWarn('admin.deliveryStatus')}: ${order['status']}'),
                                Row(
                                  children: [
                                    Expanded(
                                      child: DropdownButton<int>(
                                        isExpanded: true,
                                        hint: Text(trWarn('delivery.assignTo')),
                                        value: _selectedPersonnel[order['order_id']],
                                        items: _availablePersonnel.map((p) => DropdownMenuItem<int>(
                                          value: p['delivery_id'] as int,
                                          child: Text(p['name'] as String),
                                        )).toList(),
                                        onChanged: (v) {
                                          setState(() { _selectedPersonnel[order['order_id']] = v; });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextField(
                                        decoration: InputDecoration(
                                          hintText: trWarn('delivery.notes'),
                                          border: const OutlineInputBorder(),
                                          isDense: true,
                                        ),
                                        onChanged: (v) => _notes[order['order_id']] = v,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: _assignmentsLoading ? null : () => _assignOrder(order['order_id']),
                                      child: Text(trWarn('delivery.assignments')),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        )),
                  ],
                ),
    );
  }

  // --- ZONES TAB STATE ---
  List<Map<String, dynamic>> _zones = [];
  bool _zonesLoading = false;
  String _zonesError = '';
  bool _zonesShowDialog = false;
  Map<String, dynamic>? _editZone;

  void _openAddZone() { setState(() { _editZone = null; _zonesShowDialog = true; }); }
  void _openEditZone(Map<String, dynamic> zone) { setState(() { _editZone = zone; _zonesShowDialog = true; }); }
  void _closeZoneDialog() { setState(() { _zonesShowDialog = false; _editZone = null; }); }
  Future<void> _fetchZones() async {
    setState(() { _zonesLoading = true; _zonesError = ''; });
    try {
      _zones = await DeliveryService.getDeliveryZones();
    } catch (e) {
      _zonesError = e.toString();
    }
    setState(() { _zonesLoading = false; });
  }
  Future<void> _deleteZone(int zoneId) async {
    setState(() { _zonesLoading = true; });
    try {
      await DeliveryService.deleteDeliveryZone(zoneId);
      await _fetchZones();
    } catch (e) {
      _zonesError = e.toString();
    }
    setState(() { _zonesLoading = false; });
  }
  Future<void> _saveZone(Map<String, dynamic> data) async {
    setState(() { _zonesLoading = true; });
    try {
      if (_editZone != null) {
        await DeliveryService.updateDeliveryZone(_editZone!['zone_id'], data);
      } else {
        await DeliveryService.createDeliveryZone(data);
      }
      await _fetchZones();
      _closeZoneDialog();
    } catch (e) {
      _zonesError = e.toString();
    }
    setState(() { _zonesLoading = false; });
  }

  Widget _zonesTab(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: _fetchZones,
          child: _zonesLoading
              ? const Center(child: CircularProgressIndicator())
              : _zonesError.isNotEmpty
                  ? Center(child: Text(_zonesError, style: const TextStyle(color: Colors.red)))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(trWarn('delivery.zones'), style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 12),
                        if (_zones.isEmpty)
                          Center(child: Text(trWarn('delivery.noZones'))),
                        ..._zones.map((zone) => Card(
                              child: ListTile(
                                title: Text(zone['name_en'] ?? zone['name'] ?? ''),
                                subtitle: Text(trWarn('delivery.deliveryFee') + ': ${zone['delivery_fee'] ?? zone['fee'] ?? ''}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(icon: Icon(Icons.edit), onPressed: () => _openEditZone(zone)),
                                    IconButton(icon: Icon(Icons.delete), onPressed: () => _deleteZone(zone['zone_id'])),
                                  ],
                                ),
                              ),
                            )),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: Icon(Icons.add),
                          label: Text(trWarn('delivery.addZone')),
                          onPressed: _openAddZone,
                        ),
                      ],
                    ),
        ),
        if (_zonesShowDialog)
          ZoneDialog(
            initialZone: _editZone,
            isEdit: _editZone != null,
            onSave: _saveZone,
            onClose: _closeZoneDialog,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.lightTheme;
    final isMobile = MediaQuery.of(context).size.width < 600;
    return BlocProvider(
      create: (_) => DeliveryPersonnelCubit()..loadDeliveryPersonnel(),
      child: DefaultTabController(
        length: 4,
        child: Scaffold(
          drawer: AdminDrawer(),
          appBar: AppBar(
            title: Text(trWarn('delivery.management')),
            backgroundColor: AppTheme.whiteColor,
            foregroundColor: AppTheme.primaryColor,
            elevation: 1,
            bottom: TabBar(
              controller: _tabController,
              labelColor: AppTheme.primaryColor,
              unselectedLabelColor: AppTheme.darkColor.withOpacity(0.7),
              indicatorColor: AppTheme.primaryColor,
              tabs: [
                Tab(icon: Icon(Icons.assignment), text: trWarn('delivery.assignments')),
              //  Tab(icon: Icon(Icons.people), text: trWarn('delivery.personnel')),
                Tab(icon: Icon(Icons.map), text: trWarn('delivery.zones')),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _assignmentsTab(context),
              // Personnel Tab (existing personnel list, with profit badge)
              // RefreshIndicator(
              //   onRefresh: () async {
              //     context.read<DeliveryPersonnelCubit>().loadDeliveryPersonnel();
              //   },
              //   child: BlocBuilder<DeliveryPersonnelCubit, DeliveryPersonnelState>(
              //     builder: (context, state) {
              //     if (state is DeliveryPersonnelLoading) {
              //       return Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
              //     } else if (state is DeliveryPersonnelError) {
              //       return Center(child: Text(state.message, style: TextStyle(color: AppTheme.errorColor)));
              //     } else if (state is DeliveryPersonnelLoaded) {
              //       final personnel = state.personnel;
              //       if (personnel.isEmpty) {
              //         return Center(child: Text(trWarn('delivery.noPersonnel'), style: TextStyle(color: AppTheme.darkColor)));
              //       }
              //       if (isMobile) {
              //         return ListView.separated(
              //           padding: const EdgeInsets.all(16),
              //           itemCount: personnel.length,
              //           separatorBuilder: (_, __) => const SizedBox(height: 12),
              //           itemBuilder: (context, i) {
              //             final p = personnel[i];
              //             return Card(
              //               elevation: 2,
              //               color: AppTheme.whiteColor,
              //               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              //               child: Padding(
              //                 padding: const EdgeInsets.all(16),
              //                 child: Column(
              //                   crossAxisAlignment: CrossAxisAlignment.start,
              //                   children: [
              //                     Row(
              //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //                       children: [
              //                         Text(p.name, style: theme.textTheme.titleLarge?.copyWith(color: AppTheme.darkColor)),
              //                         Row(
              //                           children: [
              //                             IconButton(
              //                               icon: Icon(Icons.edit, color: AppTheme.primaryColor),
              //                               onPressed: () => _openEdit(p),
              //                               tooltip: trWarn('admin.edit'),
              //                             ),
                                     
              //                             IconButton(
              //                               icon: Icon(Icons.delete, color: AppTheme.errorColor),
              //                               onPressed: () => _confirmDelete(p),
              //                               tooltip: trWarn('admin.delete'),
              //                             ),
              //                           ],
              //                         ),
              //                       ],
              //                     ),
              //                     const SizedBox(height: 4),
              //                     Text('${trWarn('delivery.email')}: ${p.email}', style: TextStyle(color: AppTheme.darkColor)),
              //                     Text('${trWarn('delivery.phone')}: ${p.phone}', style: TextStyle(color: AppTheme.darkColor)),
              //                     Text('${trWarn('delivery.zone')}: ${p.zone}', style: TextStyle(color: AppTheme.darkColor)),
              //                     Text('${trWarn('delivery.vehicleType')}: ${p.vehicleType}', style: TextStyle(color: AppTheme.darkColor)),
              //                     Text('${trWarn('delivery.vehicleNumber')}: ${p.vehicleNumber}', style: TextStyle(color: AppTheme.darkColor)),
              //                     Row(
              //                       children: [
              //                         Text('${trWarn('delivery.isAvailable')}: ', style: TextStyle(color: AppTheme.darkColor)),
              //                         Icon(p.isAvailable ? Icons.check_circle : Icons.cancel, color: p.isAvailable ? AppTheme.successColor : AppTheme.errorColor),
              //                       ],
              //                     ),
              //                     Row(
              //                       children: [
              //                         Text('${trWarn('delivery.rating')}: ${p.rating ?? '-'}', style: TextStyle(color: AppTheme.darkColor)),
              //                         const SizedBox(width: 16),
              //                         Text('${trWarn('delivery.totalDeliveries')}: ${p.totalDeliveries ?? '-'}', style: TextStyle(color: AppTheme.darkColor)),
              //                       ],
              //                     ),
              //                     Row(
              //                       children: [
              //                         Text('${trWarn('delivery.isVerified')}: ', style: TextStyle(color: AppTheme.darkColor)),
              //                         Icon(p.isVerified ? Icons.check_circle : Icons.cancel, color: p.isVerified ? AppTheme.infoColor : AppTheme.darkColor.withOpacity(0.5)),
              //                       ],
              //                     ),
                               
              //                   ],
              //                 ),
              //               ),
              //             );
              //           },
              //         );
              //       }
              //       return SingleChildScrollView(
              //         scrollDirection: Axis.horizontal,
              //         child: DataTable(
              //           columns: [
              //             DataColumn(label: Text('#', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('delivery.name'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('delivery.email'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('delivery.phone'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('delivery.zone'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('delivery.vehicleType'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('delivery.vehicleNumber'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('delivery.isAvailable'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('delivery.rating'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('delivery.totalDeliveries'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('delivery.isVerified'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('delivery.profit'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //             DataColumn(label: Text(trWarn('admin.actions'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
              //           ],
              //           rows: personnel.map((p) => DataRow(cells: [
              //             DataCell(Text((personnel.indexOf(p) + 1).toString(), style: TextStyle(color: AppTheme.darkColor))),
              //             DataCell(Text(p.name, style: TextStyle(color: AppTheme.darkColor))),
              //             DataCell(Text(p.email, style: TextStyle(color: AppTheme.darkColor))),
              //             DataCell(Text(p.phone, style: TextStyle(color: AppTheme.darkColor))),
              //             DataCell(Text(p.zone, style: TextStyle(color: AppTheme.darkColor))),
              //             DataCell(Text(p.vehicleType, style: TextStyle(color: AppTheme.darkColor))),
              //             DataCell(Text(p.vehicleNumber, style: TextStyle(color: AppTheme.darkColor))),
              //             DataCell(Icon(p.isAvailable ? Icons.check_circle : Icons.cancel, color: p.isAvailable ? AppTheme.successColor : AppTheme.errorColor)),
              //             DataCell(Text(p.rating?.toString() ?? '-', style: TextStyle(color: AppTheme.darkColor))),
              //             DataCell(Text(p.totalDeliveries?.toString() ?? '-', style: TextStyle(color: AppTheme.darkColor))),
              //             DataCell(Icon(p.isVerified ? Icons.check_circle : Icons.cancel, color: p.isVerified ? AppTheme.infoColor : AppTheme.darkColor.withOpacity(0.5))),
              //             DataCell(FutureBuilder<String>(
              //               future: _getTodayEarnings(context, p.deliveryId),
              //               builder: (context, snapshot) {
              //                 final value = snapshot.data ?? '--';
              //                 return Text(value, style: TextStyle(color: AppTheme.darkColor));
              //               },
              //             )),
              //             DataCell(Row(
              //               children: [
              //                 IconButton(
              //                   icon: Icon(Icons.edit, color: AppTheme.primaryColor),
              //                   onPressed: () => _openEdit(p),
              //                   tooltip: trWarn('admin.edit'),
              //                 ),
                          
              //                 IconButton(
              //                   icon: Icon(Icons.delete, color: AppTheme.errorColor),
              //                   onPressed: () => _confirmDelete(p),
              //                   tooltip: trWarn('admin.delete'),
              //                 ),
              //               ],
              //             )),
              //           ])).toList(),
              //         ),
              //       );
              //     }
              //     return const SizedBox.shrink();
              //   },
              // ),
              // ),
               _zonesTab(context),
            ],
          ),
          floatingActionButton: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FloatingActionButton(
                heroTag: 'addPersonnel',
                onPressed: _openAdd,
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.whiteColor,
                child: const Icon(Icons.add),
                tooltip: trWarn('delivery.addPersonnel'),
              ),
              const SizedBox(height: 12),
              FloatingActionButton(
                heroTag: 'copyLoginLink',
                onPressed: _copyLoginLink,
                backgroundColor: AppTheme.infoColor,
                foregroundColor: AppTheme.whiteColor,
                child: const Icon(Icons.link),
                tooltip: trWarn('delivery.copyLoginLink'),
                mini: true,
              ),
            ],
          ),
          persistentFooterButtons: [
            // if (_showDialog)
            //   DeliveryPersonnelDialog(
            //     personnel: _editPersonnel,
            //     onClose: _closeDialog,
            //     onSave: (data) async {
            //       final cubit = BlocProvider.of<DeliveryPersonnelCubit>(context);
            //       if (_editPersonnel == null) {
            //         await cubit.addDeliveryPersonnel(data);
            //       } else {
            //         await cubit.updateDeliveryPersonnel(_editPersonnel!.deliveryId, data);
            //       }
            //       _closeDialog();
            //     },
            //   ),
            if (_showDeleteDialog && _deletePersonnel != null)
              AlertDialog(
                title: Text(trWarn('admin.delete')),
                content: Text(trWarn('delivery.deleteConfirmation')),
                actions: [
                  TextButton(
                    onPressed: _closeDeleteDialog,
                    child: Text(trWarn('admin.cancel')),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      await BlocProvider.of<DeliveryPersonnelCubit>(context).deleteDeliveryPersonnel(_deletePersonnel!.deliveryId);
                      _closeDeleteDialog();
                    },
                    child: Text(trWarn('admin.delete')),
                  ),
                ],
              ),
            if (_showEarningsDialog && _earningsPersonnel != null)
              EarningsDialog(
                personnel: _earningsPersonnel!,
                earnings: _earningsData,
                isLoading: _earningsLoading,
                onClose: _closeEarningsDialog,
              ),
          ],
        ),
      ),
    );
  }
}

// class DeliveryPersonnelDialog extends StatefulWidget {
//   final DeliveryPersonnel? personnel;
//   final VoidCallback onClose;
//   final Future<void> Function(Map<String, dynamic>) onSave;
//   const DeliveryPersonnelDialog({this.personnel, required this.onClose, required this.onSave});

//   @override
//   State<DeliveryPersonnelDialog> createState() => _DeliveryPersonnelDialogState();
// }

// class _DeliveryPersonnelDialogState extends State<DeliveryPersonnelDialog> {
//   final _formKey = GlobalKey<FormState>();
//   late TextEditingController _nameController;
//   late TextEditingController _emailController;
//   late TextEditingController _phoneController;
//   // Remove _zoneController, use dropdown for zone selection
//   int? _selectedZoneId;
//   List<Map<String, dynamic>> _zones = [];
//   bool _zonesLoading = false;
//   late TextEditingController _vehicleTypeController;
//   late TextEditingController _vehicleNumberController;
//   late TextEditingController _passwordController;
//   bool _isAvailable = true;
//   bool _isVerified = false;
//     String _zonesError = '';

//   Future<void> _fetchZones() async {
//     setState(() { _zonesLoading = true; _zonesError = ''; });
//     try {
//       _zones = await DeliveryService.getDeliveryZones();
//     } catch (e) {
//       _zonesError = e.toString();
//     }
//     setState(() { _zonesLoading = false; });
//   }
//   @override
//   void initState() {
//     super.initState();
//         _fetchZones();

//     final p = widget.personnel;
//     _nameController = TextEditingController(text: p?.name ?? '');
//     _emailController = TextEditingController(text: p?.email ?? '');
//     _phoneController = TextEditingController(text: p?.phone ?? '');
//     // _zoneController = TextEditingController(text: p?.zone ?? '');
//     _selectedZoneId = null;

//     _vehicleTypeController = TextEditingController(text: p?.vehicleType ?? '');
//     _vehicleNumberController = TextEditingController(text: p?.vehicleNumber ?? '');
//     _passwordController = TextEditingController();
//     _isAvailable = p?.isAvailable ?? true;
//     _isVerified = p?.isVerified ?? false;
//   }

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _emailController.dispose();
//     _phoneController.dispose();
//     // _zoneController.dispose();
//     _vehicleTypeController.dispose();
//     _vehicleNumberController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     //     return AlertDialog(
//       title: Text(widget.personnel == null ? trWarn('delivery.addPersonnel') : trWarn('admin.edit')),
//       content: SingleChildScrollView(
//         child: Form(
//           key: _formKey,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextFormField(
//                 controller: _nameController,
//                 decoration: InputDecoration(labelText: trWarn('delivery.name')),
//                 validator: (v) => v == null || v.isEmpty ? trWarn('delivery.name') : null,
//               ),
//               TextFormField(
//                 controller: _emailController,
//                 decoration: InputDecoration(labelText: trWarn('delivery.email')),
//                 validator: (v) => v == null || v.isEmpty ? trWarn('delivery.email') : null,
//               ),
//               TextFormField(
//                 controller: _phoneController,
//                 decoration: InputDecoration(labelText: trWarn('delivery.phone')),
//                 validator: (v) => v == null || v.isEmpty ? trWarn('delivery.phone') : null,
//               ),
//               _zonesLoading
//                   ? CircularProgressIndicator()
//                   : DropdownButtonFormField<int>(
//                       value: _selectedZoneId,
//                       decoration: InputDecoration(labelText: trWarn('delivery.zone')),
//                       items: _zones.map((zone) => DropdownMenuItem<int>(
//                         value: zone['zone_id'] as int?,
//                         child: Text(zone['name_ar'] ?? zone['name'] ?? 'Zone'),
//                       )).toList(),
//                       onChanged: (value) => setState(() => _selectedZoneId = value),
//                       validator: (v) => v == null ? trWarn('delivery.zone') : null,
//                     ),
//               TextFormField(
//                 controller: _vehicleTypeController,
//                 decoration: InputDecoration(labelText: trWarn('delivery.vehicleType')),
//                 validator: (v) => v == null || v.isEmpty ? trWarn('delivery.vehicleType') : null,
//               ),
//               TextFormField(
//                 controller: _vehicleNumberController,
//                 decoration: InputDecoration(labelText: trWarn('delivery.vehicleNumber')),
//                 validator: (v) => v == null || v.isEmpty ? trWarn('delivery.vehicleNumber') : null,
//               ),
//               if (widget.personnel == null)
//                 TextFormField(
//                   controller: _passwordController,
//                   decoration: InputDecoration(labelText: trWarn('admin.password')),
//                   obscureText: true,
//                   validator: (v) => v == null || v.isEmpty ? trWarn('admin.password') : null,
//                 ),
//               Row(
//                 children: [
//                   Checkbox(
//                     value: _isAvailable,
//                     onChanged: (v) => setState(() => _isAvailable = v ?? true),
//                   ),
//                   Text(trWarn('delivery.isAvailable')),
//                 ],
//               ),
//               Row(
//                 children: [
//                   Checkbox(
//                     value: _isVerified,
//                     onChanged: (v) => setState(() => _isVerified = v ?? false),
//                   ),
//                   Text(trWarn('delivery.isVerified')),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: widget.onClose,
//           child: Text(trWarn('admin.cancel')),
//         ),
//         ElevatedButton(
//           onPressed: () async {
//             if (_formKey.currentState?.validate() ?? false) {
//               final data = {
//                 'name': _nameController.text.trim(),
//                 'email': _emailController.text.trim(),
//                 'phone': _phoneController.text.trim(),
//                 'zone_id': _selectedZoneId,
//                 'vehicle_type': _vehicleTypeController.text.trim(),
//                 'vehicle_number': _vehicleNumberController.text.trim(),
//                 'is_available': _isAvailable ? 1 : 0,
//                 'is_verified': _isVerified ? 1 : 0,
//                 if (widget.personnel == null) 'password': _passwordController.text.trim(),
//               };
//               await widget.onSave(data);
//             }
//           },
//           child: Text(trWarn('admin.save')),
//         ),
//       ],
//     );
//   }
// }

class EarningsDialog extends StatelessWidget {
  final DeliveryPersonnel personnel;
  final Map<String, dynamic>? earnings;
  final bool isLoading;
  final VoidCallback onClose;
  const EarningsDialog({required this.personnel, required this.earnings, required this.isLoading, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${trWarn('delivery.earnings')} - ${personnel.name}'),
      content: isLoading
          ? const Center(child: CircularProgressIndicator())
          : earnings == null
              ? Text(trWarn('delivery.noEarningsData'))
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _EarningsCard(
                      label: trWarn('delivery.todayEarnings'),
                      value: earnings?['today_earnings']?.toString() ?? '0',
                      deliveries: earnings?['today_deliveries']?.toString() ?? '0',
                    ),
                    _EarningsCard(
                      label: trWarn('delivery.thisWeekEarnings'),
                      value: earnings?['this_week_earnings']?.toString() ?? '0',
                      deliveries: earnings?['this_week_deliveries']?.toString() ?? '0',
                    ),
                    _EarningsCard(
                      label: trWarn('delivery.totalEarnings'),
                      value: earnings?['total_earnings']?.toString() ?? '0',
                      deliveries: earnings?['total_deliveries']?.toString() ?? '0',
                    ),
                  ],
                ),
      actions: [
        TextButton(
          onPressed: onClose,
          child: Text(trWarn('admin.close')),
        ),
      ],
    );
  }
}

class _EarningsCard extends StatelessWidget {
  final String label;
  final String value;
  final String deliveries;
  const _EarningsCard({required this.label, required this.value, required this.deliveries});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('$value ل.س', style: const TextStyle(fontSize: 18, color: Colors.green)),
            Text('${trWarn('delivery.deliveries')}: $deliveries', style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

// Add Zone Dialog
class ZoneDialog extends StatefulWidget {
  final Map<String, dynamic>? initialZone;
  final void Function(Map<String, dynamic>) onSave;
  final VoidCallback onClose;
  final bool isEdit;
  const ZoneDialog({this.initialZone, required this.onSave, required this.onClose, this.isEdit = false});
  @override
  State<ZoneDialog> createState() => _ZoneDialogState();
}
class _ZoneDialogState extends State<ZoneDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameEnController;
  late TextEditingController _nameArController;
  late TextEditingController _descController;
  late TextEditingController _feeController;
  late TextEditingController _timeController;
  @override
  void initState() {
    super.initState();
    final z = widget.initialZone;
    _nameEnController = TextEditingController(text: z?['name_en'] ?? '');
    _nameArController = TextEditingController(text: z?['name_ar'] ?? '');
    _descController = TextEditingController(text: z?['description'] ?? '');
    _feeController = TextEditingController(text: z?['delivery_fee']?.toString() ?? '');
    _timeController = TextEditingController(text: z?['estimated_delivery_time']?.toString() ?? '');
  }
  @override
  void dispose() {
    _nameEnController.dispose();
    _nameArController.dispose();
    _descController.dispose();
    _feeController.dispose();
    _timeController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEdit ? trWarn('delivery.editZone') : trWarn('delivery.addZone')),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameEnController,
                decoration: InputDecoration(labelText: trWarn('delivery.zoneName') + ' (EN)'),
                validator: (v) => v == null || v.isEmpty ? trWarn('delivery.zoneName') : null,
              ),
              TextFormField(
                controller: _nameArController,
                decoration: InputDecoration(labelText: trWarn('delivery.zoneName') + ' (AR)'),
                validator: (v) => v == null || v.isEmpty ? trWarn('delivery.zoneName') : null,
              ),
              TextFormField(
                controller: _descController,
                decoration: InputDecoration(labelText: trWarn('delivery.description')),
              ),
              TextFormField(
                controller: _feeController,
                decoration: InputDecoration(labelText: trWarn('delivery.deliveryFee')),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? trWarn('delivery.deliveryFee') : null,
              ),
              TextFormField(
                controller: _timeController,
                decoration: InputDecoration(labelText: trWarn('delivery.estimatedDeliveryTime')),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? trWarn('delivery.estimatedDeliveryTime') : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: widget.onClose, child: Text(trWarn('admin.cancel'))),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              widget.onSave({
                'name_en': _nameEnController.text,
                'name_ar': _nameArController.text,
                'description': _descController.text,
                'delivery_fee': double.tryParse(_feeController.text) ?? 0,
                'estimated_delivery_time': int.tryParse(_timeController.text) ?? 0,
              });
            }
          },
          child: Text(widget.isEdit ? trWarn('admin.save') : trWarn('admin.add')),
        ),
      ],
    );
  }
}

// Helper widget for info cards
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Helper widget for info section cards
class _InfoSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<Widget> children;

  const _InfoSectionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

// Helper widget for info rows
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// Helper widget for timeline items
class _TimelineItem extends StatelessWidget {
  final String status;
  final String timestamp;
  final String? notes;
  final bool isLast;
  final String statusColor;
  final String statusTextColor;

  const _TimelineItem({
    required this.status,
    required this.timestamp,
    this.notes,
    required this.isLast,
    required this.statusColor,
    required this.statusTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Color(int.parse(statusColor.replaceAll('#', '0xFF'))),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  'delivery.status.$status'.tr(),
                  style: TextStyle(
                    color: Color(int.parse(statusTextColor.replaceAll('#', '0xFF'))),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 32,
                color: Colors.grey[300],
                margin: const EdgeInsets.only(top: 4),
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'delivery.status.$status'.tr(),
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              Text(
                timestamp,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              if (notes != null && notes!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  notes!,
                  style: TextStyle(color: Colors.grey[700], fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}