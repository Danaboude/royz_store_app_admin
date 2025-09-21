import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../widgets/stat_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_view.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/admin_service.dart';
import '../theme/app_theme.dart';

import '../widgets/draweradmin.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  void _onLocaleChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 900;
    final crossAxisCount = isWide ? 4 : 2;
    final bgColor = AppTheme.lightTheme.colorScheme.surface;
    return BlocProvider(
      create: (_) => DashboardCubit()..loadDashboardStats(),
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: AppTheme.whiteColor,
          elevation: 0.5,
          title: Text(
            trWarn('appTitle'),
            style: TextStyle(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          iconTheme: IconThemeData(color: AppTheme.primaryColor),
          actions: [
            _LanguageSwitcher(onLocaleChanged: _onLocaleChanged),
            IconButton(
              icon: Icon(Icons.logout, color: AppTheme.primaryColor),
              tooltip: trWarn('logout'),
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.remove('token');
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginView()),
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
        drawer: AdminDrawer(),
        body: RefreshIndicator(
          onRefresh: () async {
            context.read<DashboardCubit>().loadDashboardStats();
          },
          child: BlocBuilder<DashboardCubit, DashboardState>(
            builder: (context, state) {
              if (state is DashboardLoading) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primaryColor,
                  ),
                );
              } else if (state is DashboardError) {
                return Center(
                  child: Text(
                    state.message,
                    style: TextStyle(color: AppTheme.errorColor),
                  ),
                );
              } else if (state is DashboardLoaded) {
                final stats = state.stats;
                final cards = [
                  _AnimatedStatCard(
                    StatCard(
                      icon: Icons.shopping_cart,
                      label: trWarn('totalOrders'),
                      value: stats.totalOrders.toString(),
                      color: AppTheme.infoColor,
                    ),
                  ),
                  _AnimatedStatCard(
                    StatCard(
                      icon: Icons.attach_money,
                      label: trWarn('totalRevenue'),
                      value:
                          stats.totalRevenue.toStringAsFixed(0) +
                          ' ' +
                          trWarn('currency'),
                      color: AppTheme.successColor,
                    ),
                  ),

                  _AnimatedStatCard(
                    StatCard(
                      icon: Icons.calendar_month,
                      label: trWarn('monthRevenue'),
                      value:
                          state.monthRevenue.toStringAsFixed(0) +
                          ' ' +
                          trWarn('currency'),
                      color: AppTheme.secondaryColor,
                    ),
                  ),

                  _AnimatedStatCard(
                    StatCard(
                      icon: Icons.inventory,
                      label: trWarn('totalProducts'),
                      value: state.totalProducts.toString(),
                      color: AppTheme.darkColor,
                    ),
                  ),
                  _AnimatedStatCard(
                    StatCard(
                      icon: Icons.warning,
                      label: trWarn('outOfStockProducts'),
                      value: state.outOfStockProducts.toString(),
                      color: AppTheme.errorColor,
                    ),
                  ),
                  _AnimatedStatCard(
                    StatCard(
                      icon: Icons.pending_actions,
                      label: trWarn('pendingOrders'),
                      value: state.pendingOrders.toString(),
                      color: AppTheme.warningColor,
                    ),
                  ),
                  _AnimatedStatCard(
                    StatCard(
                      icon: Icons.bar_chart,
                      label: trWarn('averageOrderValue'),
                      value:
                          state.averageOrderValue.toStringAsFixed(0) +
                          ' ' +
                          trWarn('currency'),
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ];
                if (cards.isEmpty) {
                  return Center(
                    child: Text(
                      'No dashboard cards to display',
                      style: TextStyle(
                        color: AppTheme.errorColor,
                        fontSize: 18,
                      ),
                    ),
                  );
                }
                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trWarn('statistics'),
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.darkColor.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 20,
                          runSpacing: 20,
                          children: [
                            for (var card in cards)
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final availableWidth =
                                      MediaQuery.of(context).size.width -
                                      2 * 24 -
                                      20; // padding and spacing
                                  final cardWidth = (availableWidth / 2).clamp(
                                    140.0,
                                    400.0,
                                  );
                                  return SizedBox(
                                    width: cardWidth,
                                    child: card,
                                  );
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        Divider(
                          height: 1,
                          color: AppTheme.darkColor.withOpacity(0.3),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          trWarn('charts'),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Always show the sales by month chart
                        _SalesByMonthChart(),
                        const SizedBox(height: 32),
                        // Add Revenue Over Time chart
                        Text(
                          trWarn('revenueOverTime'),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _RevenueOverTimeChart(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                );
              }
              return Center(
                child: Text(
                  'No dashboard state matched',
                  style: TextStyle(color: AppTheme.errorColor, fontSize: 18),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AnimatedStatCard extends StatelessWidget {
  final Widget child;
  const _AnimatedStatCard(this.child);
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _LanguageSwitcher extends StatefulWidget {
  final VoidCallback? onLocaleChanged;
  const _LanguageSwitcher({this.onLocaleChanged});
  @override
  State<_LanguageSwitcher> createState() => _LanguageSwitcherState();
}

class _LanguageSwitcherState extends State<_LanguageSwitcher> {
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.only(right: 24.0, top: 8.0),
      child: GestureDetector(
        onTap: () async {
          final newLocale = isArabic ? const Locale('en') : const Locale('ar');
          await context.setLocale(newLocale);
          if (widget.onLocaleChanged != null) widget.onLocaleChanged!();
          setState(() {});
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            isArabic ? 'EN' : 'AR',
            style: TextStyle(
              color: AppTheme.whiteColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}

class _SalesByMonthChart extends StatefulWidget {
  @override
  State<_SalesByMonthChart> createState() => _SalesByMonthChartState();
}

class _SalesByMonthChartState extends State<_SalesByMonthChart> {
  late Future<List<Map<String, dynamic>>> _futureData;

  @override
  void initState() {
    super.initState();
    _futureData = AdminService.getSalesByMonth();
  }

  String _monthLabel(String monthStr) {
    // monthStr is 'YYYY-MM', return short month name
    try {
      final parts = monthStr.split('-');
      if (parts.length == 2) {
        final monthNum = int.parse(parts[1]);
        const monthNames = [
          '',
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        return trWarn(monthNames[monthNum]);
      }
    } catch (_) {}
    return monthStr;
  }

  // Helper to format large numbers for axis labels
  String _formatNumber(num value) {
    if (value >= 1000000000)
      return '${(value / 1000000000).toStringAsFixed(1)}B';
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    double chartHeight = 220;
    if (screenHeight > 800) chartHeight = 320;
    if (screenWidth < 400) chartHeight = 160;
    final chartWidth = screenWidth - 48; // 24 padding on each side
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _futureData,
      builder: (context, snapshot) {
                if (snapshot.hasError) {
                  }
        if (snapshot.hasData) {
                  }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text(trWarn('chartsComingSoon')));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text(trWarn('chartsComingSoon')));
        }
        final data = snapshot.data!;
        final barGroups = <BarChartGroupData>[];
        final months = <String>[];
        for (int i = 0; i < data.length; i++) {
          final month = data[i]['month']?.toString() ?? '';
          final revenue = (data[i]['total_revenue'] is num)
              ? data[i]['total_revenue'].toDouble()
              : double.tryParse(data[i]['total_revenue'].toString()) ?? 0.0;
          months.add(_monthLabel(month));
          barGroups.add(
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: revenue,
                  color: AppTheme.primaryColor, // Use a visible color
                  borderRadius: BorderRadius.circular(6),
                  width: 18,
                  rodStackItems: [],
                  // Add value label on top of the bar
                  borderSide: BorderSide.none,
                  // Add a value label
                  // The below is for fl_chart >=0.60.0
                  // If you use an older version, use rodStackItems or BarTooltipItem
                ),
              ],
              showingTooltipIndicators: [0],
            ),
          );
        }
        // Fix: Only use numeric values for maxY calculation
        double maxRevenue = 0.0;
        for (final e in data) {
          final val = e['total_revenue'];
          if (val is num) {
            if (val.toDouble() > maxRevenue) maxRevenue = val.toDouble();
          } else if (val is String) {
            final parsed = double.tryParse(val);
            if (parsed != null && parsed > maxRevenue) maxRevenue = parsed;
          }
        }
        // Set a minimum maxY for better visibility
        if (maxRevenue < 10) maxRevenue = 10;
        return Container(
          height: chartHeight,
          width: chartWidth,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.whiteColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.07),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxRevenue * 1.2,
              barGroups: barGroups,
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 60,
                    getTitlesWidget: (value, meta) {
                      final maxTicks = 5;
                      final step = (maxRevenue * 1.2) / maxTicks;
                      if (value % step < 1) {
                        return Text(
                          _formatNumber(value),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.darkColor.withOpacity(0.7),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx >= 0 && idx < months.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            months[idx],
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(show: false),
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  tooltipBgColor: Colors.black87,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      _formatNumber(rod.toY) + ' ' + trWarn('currency'),
                      TextStyle(
                        color: AppTheme.whiteColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RevenueOverTimeChart extends StatefulWidget {
  @override
  State<_RevenueOverTimeChart> createState() => _RevenueOverTimeChartState();
}

class _RevenueOverTimeChartState extends State<_RevenueOverTimeChart> {
  late Future<List<Map<String, dynamic>>> _futureData;

  @override
  void initState() {
    super.initState();
    _futureData = AdminService.getRevenueAnalytics();
  }

  String _formatNumber(num value) {
    if (value >= 1000000000)
      return '${(value / 1000000000).toStringAsFixed(1)}B';
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toStringAsFixed(0);
  }

  String _formatDate(String dateStr) {
    // dateStr is ISO string, return 'dd/MM' or localized
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}';
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    double chartHeight = 220;
    if (screenHeight > 800) chartHeight = 320;
    if (screenWidth < 400) chartHeight = 160;
    final chartWidth = screenWidth - 48;
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _futureData,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
                  }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text(trWarn('chartsComingSoon')));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text(trWarn('chartsComingSoon')));
        }
        final data = snapshot.data!;
        final spots = <FlSpot>[];
        final dates = <String>[];
        double maxRevenue = 0.0;
        for (int i = 0; i < data.length; i++) {
          final dateStr = data[i]['date']?.toString() ?? '';
          final revenue = (data[i]['daily_revenue'] is num)
              ? data[i]['daily_revenue'].toDouble()
              : double.tryParse(data[i]['daily_revenue'].toString()) ?? 0.0;
          if (revenue > maxRevenue) maxRevenue = revenue;
          spots.add(FlSpot(i.toDouble(), revenue));
          dates.add(_formatDate(dateStr));
        }
        if (maxRevenue < 10) maxRevenue = 10;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            height: chartHeight,
            width: chartWidth < dates.length * 60
                ? dates.length * 60
                : chartWidth,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.whiteColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxRevenue * 1.2,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppTheme.primaryColor,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(show: false),
                    showingIndicators: List.generate(spots.length, (i) => i),
                  ),
                ],
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: Colors.black87,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        return LineTooltipItem(
                          _formatNumber(spot.y) + ' ' + trWarn('currency'),
                          TextStyle(
                            color: AppTheme.whiteColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      getTitlesWidget: (value, meta) {
                        final maxTicks = 5;
                        final step = (maxRevenue * 1.2) / maxTicks;
                        if (value % step < 1) {
                          return Text(
                            _formatNumber(value),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.darkColor.withOpacity(0.7),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < dates.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              dates[idx],
                              style: TextStyle(
                                fontSize: 10,
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
              ),
            ),
          ),
        );
      },
    );
  }
}
