import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RevenueData {
  final DateTime date;
  final double value;

  RevenueData({required this.date, required this.value});

  factory RevenueData.fromJson(Map<String, dynamic> json) => RevenueData(
    date: DateTime.parse(json['month'] ?? json['sale_date']),
    value: (json['total_revenue'] ?? (json['income'] ?? 0.0) as num).toDouble(),
  );
}

class DashboardService {
  final SupabaseClient supabase;

  DashboardService(this.supabase);
  final formatter = NumberFormat.currency(symbol: '₦');

  Future<List<FlSpot>> getMonthlyRevenueSpots() async {
    try {
      // 1. Fetch from your Supabase View
      final List<Map<String, dynamic>> response = await supabase
          .schema('api')
          .from('monthly_revenue_performance')
          .select();

      // 2. Map to your model
      final List<RevenueData> revenueList = response
          .map((j) => RevenueData.fromJson(j))
          .toList();

      // 3. Sort by date
      revenueList.sort((a, b) => a.date.compareTo(b.date));

      // 4. Convert to FlSpots using the ACTUAL month number
      return revenueList.map((data) {
        // data.date.month returns 1 for Jan, 2 for Feb, 3 for Mar...
        // We subtract 1 so that Jan = 0, Feb = 1, Mar = 2 to match your labels list index
        return FlSpot((data.date.month - 1).toDouble(), data.value);
      }).toList();
    } catch (e) {
      debugPrint('Error fetching revenue: $e');
      return [];
    }
  }

  Future<Map<String, List<FlSpot>>> getYoYRevenueSpots() async {
    final currentYear = DateTime.now().year;

    final response = await supabase
        .schema('api')
        .from('sales_performance_yoy')
        .select()
        .order('month_num', ascending: true);

    List<FlSpot> currentYearSpots = [];
    List<FlSpot> previousYearSpots = [];

    for (var row in response) {
      final year = (row['sale_year'] as num).toInt();
      final month = (row['month_num'] as num).toInt();
      final revenue = (row['revenue'] as num).toDouble();

      // Month - 1 because our 'labels' list starts at index 0 (JAN)
      final spot = FlSpot((month - 1).toDouble(), revenue);

      if (year == currentYear) {
        currentYearSpots.add(spot);
      } else {
        previousYearSpots.add(spot);
      }
    }

    return {'current': currentYearSpots, 'previous': previousYearSpots};
  }

  Future<List<FlSpot>> getDailyRevenueSpots() async {
    final response = await supabase
        .schema('api')
        .from('daily_revenue_performance')
        .select()
        .order('sale_date', ascending: true);

    final List<RevenueData> dailyList = response
        .map((j) => RevenueData.fromJson(j))
        .toList();

    return dailyList.asMap().entries.map((entry) {
      // entry.key will be 0 to 29
      return FlSpot(entry.key.toDouble(), entry.value.value);
    }).toList();
  }

  Future<DailySummary> getDailyRevenueSummary() async {
    final response = await supabase
        .schema('api')
        .from('daily_revenue_performance')
        .select()
        .or('period_label.eq.today,period_label.eq.yesterday');

    return DailySummary.fromRows(response);
  }

  /// Fetch data for the Best Selling Categories Pie Chart
  Future<List<CategoryReport>> getCategoryDistribution() async {
    try {
      final response = await supabase
          .schema('api')
          .from('best_selling_categories')
          .select();
      return (response as List).map((j) => CategoryReport.fromJson(j)).toList();
    } catch (e) {
      debugPrint('Error fetching category distribution: $e');
      return [];
    }
  }

  /// Fetch data for the Location Performance Pie Chart
  Future<List<LocationReport>> getLocationPerformance() async {
    try {
      final response = await supabase
          .schema('api')
          .from('location_performance')
          .select();
      return (response as List).map((j) => LocationReport.fromJson(j)).toList();
    } catch (e) {
      debugPrint('Error fetching location performance: $e');
      return [];
    }
  }

  /// Fetch Best and Least performing models for the current month
  Future<Map<String, MonthlyPerformance?>> getMonthlyModelStats() async {
    try {
      final response = await supabase
          .schema('api')
          .from('monthly_model_performance')
          .select();

      final allData = (response as List)
          .map((j) => MonthlyPerformance.fromJson(j))
          .toList();

      final now = DateTime.now();
      // Filter for the current calendar month
      final currentMonthItems = allData
          .where(
            (item) =>
                item.month.year == now.year && item.month.month == now.month,
          )
          .toList();

      if (currentMonthItems.isEmpty) {
        return {'best': null, 'least': null, 'most_sold': null};
      }

      // Sort by revenue descending
      currentMonthItems.sort((a, b) => b.revenue.compareTo(a.revenue));

      return {
        'best': currentMonthItems.first,
        'least': currentMonthItems.last,
        'most_sold': currentMonthItems.singleWhere((item) {
          MonthlyPerformance currentMostSold = currentMonthItems.first;
          for (var i = 0; i < currentMonthItems.length; i++) {
            if (currentMonthItems[i].unitsSold > currentMostSold.unitsSold) {
              currentMostSold = currentMonthItems[i];
            }
          }
          return item == currentMostSold;
        }),
      };
    } catch (e) {
      debugPrint('Error fetching monthly model stats: $e');
      return {'best': null, 'least': null};
    }
  }
}

class DailySummary {
  final double todayRevenue;
  final double yesterdayRevenue;

  DailySummary({required this.todayRevenue, required this.yesterdayRevenue});

  double get percentageChange {
    if (yesterdayRevenue == 0) return todayRevenue > 0 ? 100.0 : 0.0;
    return ((todayRevenue - yesterdayRevenue) / yesterdayRevenue) * 100;
  }

  factory DailySummary.fromRows(List<Map<String, dynamic>> rows) {
    double today = 0;
    double yesterday = 0;

    for (var row in rows) {
      if (row['period_label'] == 'today') {
        today = (row['revenue'] as num).toDouble();
      }
      if (row['period_label'] == 'yesterday') {
        yesterday = (row['revenue'] as num).toDouble();
      }
    }

    return DailySummary(todayRevenue: today, yesterdayRevenue: yesterday);
  }
}

class CategoryReport {
  final String name;
  final double revenue;

  CategoryReport({required this.name, required this.revenue});

  factory CategoryReport.fromJson(Map<String, dynamic> json) => CategoryReport(
    name: json['category_name'] ?? 'Unknown',
    revenue: (json['total_revenue'] as num? ?? 0.0).toDouble(),
  );
}

class LocationReport {
  final String name;
  final double revenue;

  LocationReport({required this.name, required this.revenue});

  factory LocationReport.fromJson(Map<String, dynamic> json) => LocationReport(
    name: json['location_name'] ?? 'Unknown',
    revenue: (json['total_revenue'] as num? ?? 0.0).toDouble(),
  );
}

class MonthlyPerformance {
  final DateTime month;
  final String productName;
  final int unitsSold;
  final double revenue;
  final double profit; // New field

  MonthlyPerformance({
    required this.month,
    required this.productName,
    required this.unitsSold,
    required this.revenue,
    required this.profit,
  });

  factory MonthlyPerformance.fromJson(Map<String, dynamic> json) =>
      MonthlyPerformance(
        month: DateTime.parse(json['sale_month']),
        productName: json['name'] ?? 'N/A',
        unitsSold: (json['units_sold'] as num? ?? 0).toInt(),
        revenue: (json['total_revenue'] as num? ?? 0.0).toDouble(),
        profit: (json['total_profit'] as num? ?? 0.0).toDouble(),
      );
}
