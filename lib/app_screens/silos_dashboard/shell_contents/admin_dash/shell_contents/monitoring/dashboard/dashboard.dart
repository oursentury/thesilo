import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/monitoring/dashboard/models.dart';
import 'package:thesilo/custom_widgets/dashboard/line_card.dart';
import 'package:thesilo/custom_widgets/dashboard/pie_card.dart';
import 'package:thesilo/custom_widgets/dashboard/stat_card.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class Dashboard extends ConsumerStatefulWidget {
  const Dashboard({super.key});

  @override
  ConsumerState<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<Dashboard>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;

  @override
  void initState() {
    super.initState();
    _popoverController = FPopoverController(vsync: this);
  }

  @override
  void dispose() {
    _popoverController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);

    final formatter = NumberFormat.currency(locale: 'en_US', symbol: "${SharedResources.managerCompanySetting!.reportingCurrency} ");

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      color: context.theme.colors.background,
      alignment: Alignment.center,
      child: Column(
        spacing: 30,
        children: [
          Row(
            spacing: 10,
            children: [
              const SizedBox(width: 10),
              FBreadcrumb(
                children: [
                  FBreadcrumbItem(onPress: null, child: const Text('The Silo')),
                  FBreadcrumbItem(
                    current: true,
                    onPress: null,
                    child: Text('Dashboard', style: context.theme.typography.sm
                        .copyWith(
                          color: context.theme
                              .extension<Accent>()
                              .color,
                          fontWeight: FontWeight.w500,
                        ),),
                  ),
                ],
              ),
              const Expanded(child: SizedBox()),
              FButton.icon(
                onPress: () {
                  setState(() {
                    ref.invalidate(SharedResources.locationsNotifierProvider);
                  });
                },
                child: Icon(
                  FIcons.refreshCw,
                  color: context.theme.colors.primary,
                ),
              ),
            ],
          ),
          Expanded(
            child: locationsAsync.when(
              loading: () => LockedThread(),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (locations) {
                if (locations.isEmpty) {
                  debugPrint('$locations');
                  return const Center(child: Text('No locations found'));
                }
                return SingleChildScrollView(
                  scrollDirection: Axis
                      .vertical, // Vertical on the outside is usually better for UX
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: const EdgeInsets.all(0.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        spacing: 40,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment
                                .start, // Keeps cards aligned at top
                            children: [
                              SizedBox(
                                width: 610,
                                child: FutureBuilder<List<FlSpot>>(
                                  future: DashboardService(
                                    ref.read(
                                      SharedResources.supabaseClientProvider,
                                    ),
                                  ).getMonthlyRevenueSpots(),
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return Container(
                                        height: 400,
                                        decoration: BoxDecoration(
                                          color: context.theme.colors.border,
                                        ),
                                        child: Center(
                                          child: FCircularProgress(),
                                        ),
                                      ); // Or a forui Skeleton
                                    }

                                    if (!snapshot.hasData ||
                                        snapshot.data!.isEmpty) {
                                      return StepLineCard(
                                        title: 'MoM Revenue',
                                        subtitle:
                                            'No data found for this period.',
                                        bars: [
                                          LineChartBarData(
                                            spots: [],
                                            isStepLineChart: true,
                                            isCurved: true,
                                            color: context.theme.colors.primary,
                                            barWidth: 2,
                                            isStrokeCapRound: true,
                                            dotData: const FlDotData(
                                              show: true,
                                            ),
                                            belowBarData: BarAreaData(
                                              show: true,
                                              color: context.theme
                                                  .extension<Accent>()
                                                  .color
                                                  .withValues(alpha: 0.05),
                                            ),
                                          ),
                                        ],
                                        formatter: NumberFormat.currency(
                                          symbol: '₦',
                                        ),
                                        labels: [
                                          'JAN',
                                          'FEB',
                                          'MAR',
                                          'APR',
                                          'JUN',
                                          'JUL',
                                          'AUG',
                                          'SEP',
                                          'OCT',
                                          'NOV',
                                          'DEC',
                                        ],
                                      );
                                    }

                                    return StepLineCard(
                                      title: 'Monthly Revenue',
                                      subtitle: 'Net revenue after discounts',
                                      bars: [
                                        LineChartBarData(
                                          spots: snapshot.data!,
                                          isStepLineChart: true,
                                          isCurved: true,
                                          color: context.theme.colors.primary,
                                          barWidth: 2,
                                          isStrokeCapRound: true,
                                          dotData: const FlDotData(show: true),
                                          belowBarData: BarAreaData(
                                            show: true,
                                            color: context.theme
                                                .extension<Accent>()
                                                .color
                                                .withValues(alpha: 0.05),
                                          ),
                                        ),
                                      ],
                                      formatter: NumberFormat.currency(
                                        symbol: '₦',
                                      ),
                                      labels: [
                                        'JAN',
                                        'FEB',
                                        'MAR',
                                        'APR',
                                        'JUN',
                                        'JUL',
                                        'AUG',
                                        'SEP',
                                        'OCT',
                                        'NOV',
                                        'DEC',
                                      ],
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(
                                width: 20,
                              ), // Spacing instead of 'spacing' property for clarity
                              SizedBox(
                                width: 610, // Fixed width instead of Expanded
                                child: FutureBuilder<Map<String, List<FlSpot>>>(
                                  future: DashboardService(
                                    ref.read(
                                      SharedResources.supabaseClientProvider,
                                    ),
                                  ).getYoYRevenueSpots(),
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return Container(
                                        height: 400,
                                        decoration: BoxDecoration(
                                          color: context.theme.colors.border,
                                        ),
                                        child: Center(
                                          child: FCircularProgress(),
                                        ),
                                      ); // Or a forui Skeleton
                                    }

                                    if (!snapshot.hasData ||
                                        snapshot.data!.isEmpty) {
                                      return StepLineCard(
                                        title: 'MoM Revenue',
                                        subtitle:
                                            'No data found for this period.',
                                        bars: [
                                          LineChartBarData(
                                            spots: [],
                                            isStepLineChart: false,
                                            isCurved: true,
                                            color: context.theme.colors.primary,
                                            barWidth: 2,
                                            isStrokeCapRound: true,
                                            dotData: const FlDotData(
                                              show: true,
                                            ),
                                            belowBarData: BarAreaData(
                                              show: true,
                                              color: context.theme
                                                  .extension<Accent>()
                                                  .color
                                                  .withValues(alpha: 0.05),
                                            ),
                                          ),
                                        ],
                                        formatter: NumberFormat.currency(
                                          symbol: '₦',
                                        ),
                                        labels: [
                                          'JAN',
                                          'FEB',
                                          'MAR',
                                          'APR',
                                          'MAY',
                                          'JUN',
                                          'JUL',
                                          'AUG',
                                          'SEP',
                                          'OCT',
                                          'NOV',
                                          'DEC',
                                        ],
                                      );
                                    }

                                    return StepLineCard(
                                      title: 'YoY Sales Performance',
                                      subtitle: 'Comparing last year revenue to this year',
                                      bars: [
                                        LineChartBarData(
                                          spots: snapshot.data!['previous']!,
                                          isStepLineChart: true,
                                          color: context
                                              .theme
                                              .colors
                                              .muted, // Dimmed color for background data
                                          barWidth: 1,
                                          dashArray: [
                                            5,
                                            5,
                                          ], // Make it dashed to differentiate
                                          dotData: const FlDotData(show: false),
                                        ),
                                        // Current Year (Primary Color)
                                        LineChartBarData(
                                          spots: snapshot.data!['current']!,
                                          isStepLineChart: true,
                                          color: context.theme.colors.primary,
                                          barWidth: 3,
                                          dotData: const FlDotData(show: true),
                                        ),
                                      ],
                                      formatter: NumberFormat.currency(
                                        symbol: '₦',
                                      ),
                                      labels: [
                                        'JAN',
                                        'FEB',
                                        'MAR',
                                        'APR',
                                        'MAY',
                                        'JUN',
                                        'JUL',
                                        'AUG',
                                        'SEP',
                                        'OCT',
                                        'NOV',
                                        'DEC',
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            spacing: 20,
                            children: [
                              FutureBuilder<DailySummary>(
                                future: DashboardService(
                                  ref.read(
                                    SharedResources.supabaseClientProvider,
                                  ),
                                ).getDailyRevenueSummary(),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) {
                                    return StatCard(label: "Today's Revenue", value: "No data available",
                                      icon: FIcons.banknote); // forui loading state
                                  }

                                  final summary = snapshot.data!;
                                  final isPositive = summary.percentageChange >= 0;

                                  return StatCard(
                                    label: "Today's Revenue",
                                    value: formatter.format(summary.todayRevenue),
                                    icon: FIcons.banknote,
                                    // You can add a subtitle or trailing widget for the trend
                                    subtitle: Text(
                                      "${isPositive ? '↑' : '↓'} ${summary.percentageChange.abs().toStringAsFixed(1)}%",
                                      style: TextStyle(
                                        color: isPositive ? Colors.green : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              FutureBuilder<Map<String, MonthlyPerformance?>>(
                                future: DashboardService(
                                  ref.read(
                                    SharedResources.supabaseClientProvider,
                                  ),
                                ).getMonthlyModelStats(),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) {
                                    return StatCard(label: "This Month's best (By Profit)", value: "No data available",
                                      icon: FIcons.banknote); // forui loading state
                                  }

                                  final stats = snapshot.data!;
                                  final best = stats['best'];

                                  return StatCard(
                                    label: "This Month's Best (By Profit)",
                                    subtitle: Text(best!.productName),
                                    value: formatter.format(best.profit),
                                    icon: FIcons.banknote,
                                  );
                                },
                              ),
                              FutureBuilder<Map<String, MonthlyPerformance?>>(
                                future: DashboardService(
                                  ref.read(
                                    SharedResources.supabaseClientProvider,
                                  ),
                                ).getMonthlyModelStats(),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) {
                                    return StatCard(label: "This Month's best (By Profit)", value: "No data available",
                                      icon: FIcons.banknote); // forui loading state
                                  }

                                  final stats = snapshot.data!;
                                  final least = stats['least'];

                                  return StatCard(
                                    label: "This Month's Least (By Profit)",
                                    subtitle: Text(least!.productName),
                                    value: formatter.format(least.profit),
                                    icon: FIcons.banknote,
                                  );
                                },
                              ),
                              FutureBuilder<Map<String, MonthlyPerformance?>>(
                                future: DashboardService(
                                  ref.read(
                                    SharedResources.supabaseClientProvider,
                                  ),
                                ).getMonthlyModelStats(),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) {
                                    return StatCard(label: "Most Sold", value: "No data available",
                                      icon: FIcons.banknote); // forui loading state
                                  }

                                  final stats = snapshot.data!;
                                  final mostSold = stats['most_sold'];

                                  return StatCard(
                                    label: "This Month's Most Sold",
                                    subtitle: Text(mostSold!.productName),
                                    value: mostSold.unitsSold.toString(),
                                    icon: FIcons.banknote,
                                  );
                                },
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment
                                .start,
                            children: [
                              SizedBox(
                                width: 610,
                                child: FutureBuilder<List<CategoryReport>>(
                                  future: DashboardService(
                                    ref.read(
                                      SharedResources.supabaseClientProvider,
                                    ),
                                  ).getCategoryDistribution(),
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return Container(
                                        height: 400,
                                        decoration: BoxDecoration(
                                          color: context.theme.colors.border,
                                        ),
                                        child: Center(
                                          child: FCircularProgress(),
                                        ),
                                      ); // Or a forui Skeleton
                                    }

                                    if (!snapshot.hasData ||
                                        snapshot.data!.isEmpty) {
                                      return PieChartCard(
                                        title: 'Monthly Revenue by Category',
                                        data: [],
                                        height: 300,
                                      );
                                    }

                                    return PieChartCard(
                                      title: 'Monthly Revenue by Category',
                                      data: snapshot.data!.map((c) => ChartData(label: c.name, value: c.revenue)).toList(),
                                      height: 300,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(
                                width: 20,
                              ), // Spacing instead of 'spacing' property for clarity
                              SizedBox(
                                width: 610,
                                child: FutureBuilder<List<LocationReport>>(
                                  future: DashboardService(
                                    ref.read(
                                      SharedResources.supabaseClientProvider,
                                    ),
                                  ).getLocationPerformance(),
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return Container(
                                        height: 400,
                                        decoration: BoxDecoration(
                                          color: context.theme.colors.border,
                                        ),
                                        child: Center(
                                          child: FCircularProgress(),
                                        ),
                                      ); // Or a forui Skeleton
                                    }

                                    if (!snapshot.hasData ||
                                        snapshot.data!.isEmpty) {
                                      return PieChartCard(
                                        title: 'Monthly Revenue by Location',
                                        data: [],
                                        height: 300,
                                      );
                                    }

                                    return PieChartCard(
                                      title: 'Monthly Revenue by Location',
                                      data: snapshot.data!.map((c) => ChartData(label: c.name, value: c.revenue)).toList(),
                                      height: 300,
                                    );
                                  },
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
