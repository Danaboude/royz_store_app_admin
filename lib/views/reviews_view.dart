import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../viewmodels/reviews_cubit.dart';
import '../models/review.dart';
import '../theme/app_theme.dart';
import '../widgets/draweradmin.dart';
import '../viewmodels/dashboard_viewmodel.dart'; // For trWarn function

class ReviewsView extends StatefulWidget {
  @override
  State<ReviewsView> createState() => _ReviewsViewState();
}

class _ReviewsViewState extends State<ReviewsView> {
  int page = 1;
  int total = 0;
  int pageSize = 20;
  String search = '';
  String searchInput = '';
  int? editId;
  int? deletingId;
  int? confirmDeleteId;
  bool saving = false;
  bool exporting = false;
  Map<String, dynamic> editValue = {};
  final searchController = TextEditingController();
  late ReviewsCubit _reviewsCubit;

  @override
  void initState() {
    super.initState();
    _reviewsCubit = ReviewsCubit();
    _fetchReviews();
  }

  @override
  void dispose() {
    _reviewsCubit.close();
    super.dispose();
  }

  void _fetchReviews() {
    _reviewsCubit.searchReviews(page: page, limit: pageSize, search: search);
  }

  void _onSearch() {
    setState(() {
      page = 1;
      search = searchInput;
    });
    _fetchReviews();
  }

  void _onClearSearch() {
    setState(() {
      searchInput = '';
      search = '';
      page = 1;
    });
    searchController.clear();
    _fetchReviews();
  }

  void _onEdit(Review review) {
    setState(() {
      editId = review.reviewId;
      editValue = {'rating': review.rating, 'comment': review.comment};
    });
  }

  void _onCancelEdit() {
    setState(() {
      editId = null;
      editValue = {};
    });
  }

  Future<void> _onSaveEdit(ReviewsCubit cubit) async {
    if (editId == null) return;
    setState(() { saving = true; });
    await cubit.updateReview(editId!, editValue, page: page, limit: pageSize, search: search);
    setState(() { saving = false; editId = null; editValue = {}; });
  }

  void _onDelete(int id) {
    setState(() { confirmDeleteId = id; });
  }

  Future<void> _onConfirmDelete(ReviewsCubit cubit) async {
    if (confirmDeleteId == null) return;
    setState(() { deletingId = confirmDeleteId; });
    await cubit.deleteReview(confirmDeleteId!, page: page, limit: pageSize, search: search);
    setState(() { deletingId = null; confirmDeleteId = null; });
  }

  Future<void> _onExport(ReviewsCubit cubit) async {
    setState(() { exporting = true; });
    final data = await cubit.exportReviews(search: search);
    // You would need to implement file saving logic for Excel export here
    setState(() { exporting = false; });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Exported (mock)')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.lightTheme;
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Scaffold(
        drawer: AdminDrawer(),
        appBar: AppBar(
          title: Text(trWarn('common.reviews')),
          backgroundColor: AppTheme.whiteColor,
          foregroundColor: AppTheme.primaryColor,
          elevation: 1,
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            _reviewsCubit.searchReviews(page: page, limit: pageSize, search: search);
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: BlocBuilder<ReviewsCubit, ReviewsState>(
              bloc: _reviewsCubit,
              builder: (context, state) {
              List<Review> reviews = [];
              if (state is ReviewsLoaded) {
                reviews = state.reviews;
                total =reviews.length;
                page =  1;
              }
              if (state is ReviewsLoading) {
                return Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
              }
              if (state is ReviewsError) {
                return Center(child: Text(state.message, style: TextStyle(color: AppTheme.errorColor)));
              }
              return Column(
                children: [
                  // Search bar and export
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          decoration: InputDecoration(
                            hintText: trWarn('admin.searchUsersPlaceholder'),
                            prefixIcon: Icon(Icons.search, color: AppTheme.primaryColor),
                            suffixIcon: searchInput.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.clear, color: AppTheme.darkColor.withOpacity(0.7)),
                                    onPressed: _onClearSearch,
                                  )
                                : null,
                          ),
                          onChanged: (v) => setState(() => searchInput = v),
                          onSubmitted: (_) => _onSearch(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: exporting ? null : () => _onExport(_reviewsCubit),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: AppTheme.whiteColor,
                        ),
                        child: exporting
                            ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.whiteColor))
                            : Text(trWarn('payments.exportExcel')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: reviews.isEmpty
                        ? Center(child: Text(trWarn('admin.noDataAvailable'), style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7))))
                        : isMobile
                            ? ListView.separated(
                                itemCount: reviews.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (context, i) {
                                  final r = reviews[i];
                                  final inEdit = editId == r.reviewId;
                                  return Card(
                                    color: AppTheme.whiteColor,
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(r.productName ?? '-', style: theme.textTheme.titleLarge?.copyWith(color: AppTheme.darkColor)),
                                          Text('${trWarn('admin.customerName')}: ${r.customerName ?? '-'}', style: TextStyle(color: AppTheme.darkColor)),
                                          inEdit
                                              ? Row(
                                                  children: [
                                                    Text('${trWarn('admin.rating')}: ', style: TextStyle(color: AppTheme.darkColor)),
                                                    SizedBox(
                                                      width: 40,
                                                      child: TextField(
                                                        keyboardType: TextInputType.number,
                                                        controller: TextEditingController(text: editValue['rating']?.toString() ?? ''),
                                                        onChanged: (v) => setState(() => editValue['rating'] = int.tryParse(v) ?? 0),
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : Text('${trWarn('admin.rating')}: ${r.rating}', style: TextStyle(color: AppTheme.darkColor)),
                                          inEdit
                                              ? TextField(
                                                  controller: TextEditingController(text: editValue['comment'] ?? ''),
                                                  onChanged: (v) => setState(() => editValue['comment'] = v),
                                                )
                                              : Text('${trWarn('admin.comment')}: ${r.comment}', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.8))),
                                          Text('${trWarn('admin.createdAt')}: ${r.createdAt}', style: TextStyle(color: AppTheme.darkColor.withOpacity(0.7))),
                                          Row(
                                            children: [
                                              if (inEdit)
                                                ...[
                                                  ElevatedButton(
                                                    onPressed: saving ? null : () => _onSaveEdit(_reviewsCubit),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: AppTheme.primaryColor,
                                                      foregroundColor: AppTheme.whiteColor,
                                                    ),
                                                    child: saving ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.whiteColor)) : Text(trWarn('admin.save')),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  TextButton(
                                                    onPressed: saving ? null : _onCancelEdit,
                                                    style: TextButton.styleFrom(
                                                      foregroundColor: AppTheme.primaryColor,
                                                    ),
                                                    child: Text(trWarn('admin.cancel')),
                                                  ),
                                                ]
                                              else ...[
                                                ElevatedButton(
                                                  onPressed: () => _onEdit(r),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: AppTheme.primaryColor,
                                                    foregroundColor: AppTheme.whiteColor,
                                                  ),
                                                  child: Text(trWarn('admin.edit')),
                                                ),
                                                const SizedBox(width: 8),
                                                ElevatedButton(
                                                  onPressed: () => _onDelete(r.reviewId),
                                                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor, foregroundColor: AppTheme.whiteColor),
                                                  child: Text(trWarn('admin.delete')),
                                                ),
                                              ]
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: DataTable(
                                  columns: [
                                    DataColumn(label: Text(trWarn('admin.productName'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text(trWarn('admin.customerName'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text(trWarn('admin.rating'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text(trWarn('admin.comment'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text(trWarn('admin.createdAt'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text(trWarn('admin.actions'), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))),
                                  ],
                                  rows: reviews.map((r) {
                                    final inEdit = editId == r.reviewId;
                                    return DataRow(cells: [
                                      DataCell(Text(r.productName ?? '-', style: TextStyle(color: AppTheme.darkColor))),
                                      DataCell(Text(r.customerName ?? '-', style: TextStyle(color: AppTheme.darkColor))),
                                      DataCell(
                                        inEdit
                                            ? SizedBox(
                                                width: 40,
                                                child: TextField(
                                                  keyboardType: TextInputType.number,
                                                  controller: TextEditingController(text: editValue['rating']?.toString() ?? ''),
                                                  onChanged: (v) => setState(() => editValue['rating'] = int.tryParse(v) ?? 0),
                                                ),
                                              )
                                            : Text(r.rating.toString(), style: TextStyle(color: AppTheme.darkColor)),
                                      ),
                                      DataCell(
                                        inEdit
                                            ? TextField(
                                                controller: TextEditingController(text: editValue['comment'] ?? ''),
                                                onChanged: (v) => setState(() => editValue['comment'] = v),
                                              )
                                            : Text(r.comment, style: TextStyle(color: AppTheme.darkColor)),
                                      ),
                                      DataCell(Text(r.createdAt, style: TextStyle(color: AppTheme.darkColor))),
                                      DataCell(Row(
                                        children: [
                                          if (inEdit)
                                            ...[
                                              ElevatedButton(
                                                onPressed: saving ? null : () => _onSaveEdit(_reviewsCubit),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppTheme.primaryColor,
                                                  foregroundColor: AppTheme.whiteColor,
                                                ),
                                                child: saving ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.whiteColor)) : Text(trWarn('admin.save')),
                                              ),
                                              const SizedBox(width: 8),
                                              TextButton(
                                                onPressed: saving ? null : _onCancelEdit,
                                                style: TextButton.styleFrom(
                                                  foregroundColor: AppTheme.primaryColor,
                                                ),
                                                child: Text(trWarn('admin.cancel')),
                                              ),
                                            ]
                                          else ...[
                                            ElevatedButton(
                                              onPressed: () => _onEdit(r),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppTheme.primaryColor,
                                                foregroundColor: AppTheme.whiteColor,
                                              ),
                                              child: Text(trWarn('admin.edit')),
                                            ),
                                            const SizedBox(width: 8),
                                            ElevatedButton(
                                              onPressed: () => _onDelete(r.reviewId),
                                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor, foregroundColor: AppTheme.whiteColor),
                                              child: Text(trWarn('admin.delete')),
                                            ),
                                          ]
                                        ],
                                      )),
                                    ]);
                                  }).toList(),
                                ),
                              ),
                  ),
                  // Pagination
                  if (total > pageSize)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: Icon(Icons.chevron_left, color: AppTheme.primaryColor),
                          onPressed: page > 1 ? () => setState(() { page -= 1; _fetchReviews(); }) : null,
                        ),
                        Text('$page / ${((total + pageSize - 1) / pageSize).floor()}', style: TextStyle(color: AppTheme.darkColor)),
                        IconButton(
                          icon: Icon(Icons.chevron_right, color: AppTheme.primaryColor),
                          onPressed: page < ((total + pageSize - 1) / pageSize).floor() ? () => setState(() { page += 1; _fetchReviews(); }) : null,
                        ),
                      ],
                    ),
                  // Delete confirmation dialog
                  if (confirmDeleteId != null)
                    AlertDialog(
                      title: Text(trWarn('banners.confirmDelete')),
                      content: Text(trWarn('admin.delete')),
                      actions: [
                        TextButton(
                          onPressed: () => setState(() => confirmDeleteId = null),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.primaryColor,
                          ),
                          child: Text(trWarn('admin.cancel')),
                        ),
                        ElevatedButton(
                          onPressed: () => _onConfirmDelete(_reviewsCubit),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.errorColor,
                            foregroundColor: AppTheme.whiteColor,
                          ),
                          child: Text(trWarn('admin.delete')),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
        ),
      
    );
  }
} 