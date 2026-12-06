import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../bloc/admin_workflow_cubit.dart';
import '../../../bloc/system_utility_cubit.dart';
import '../../../students/presentation/bloc/directory_cubit.dart';
import '../../../../teacher/bloc/teaching_cubit.dart';

class MobileReportsPage extends StatefulWidget {
  final bool isStaff;
  const MobileReportsPage({super.key, this.isStaff = false});

  @override
  State<MobileReportsPage> createState() => _MobileReportsPageState();
}

class _MobileReportsPageState extends State<MobileReportsPage> {
  String _selectedClass = 'All Classes';
  String _reportType = 'Academic Performance';
  DateTimeRange? _dateRange;

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _dateRange ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 30)),
            end: now,
          ),
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  void _showGeneratedReportDialog(
    BuildContext context, {
    required int studentCount,
    required double avgAttendance,
    required double avgMarks,
    required double passRate,
    required double feesCollected,
    required double feesPending,
  }) {
    final rangeText = _dateRange == null
        ? 'All Dates'
        : '${DateFormat('dd MMM yyyy').format(_dateRange!.start)} - ${DateFormat('dd MMM yyyy').format(_dateRange!.end)}';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$_reportType Report'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Class Scope: $_selectedClass'),
            Text('Date Range: $rangeText'),
            const Divider(),
            Text('Total Students: $studentCount'),
            Text('Average Attendance: ${avgAttendance.toStringAsFixed(1)}%'),
            Text('Average Marks: ${avgMarks.toStringAsFixed(1)}%'),
            Text('Pass Rate: ${passRate.toStringAsFixed(1)}%'),
            Text('Fees Collected: ₹${feesCollected.toStringAsFixed(0)}'),
            Text('Pending Fees: ₹${feesPending.toStringAsFixed(0)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dirState = context.watch<DirectoryCubit>().state;
    final teachState = context.watch<TeachingCubit>().state;
    final wfState = context.watch<AdminWorkflowCubit>().state;

    final students = dirState is DirectoryLoaded ? dirState.students : <Student>[];
    final classes = dirState is DirectoryLoaded ? dirState.classes : <ClassEntity>[];
    final marks = teachState is TeachingLoaded ? teachState.marks : <Mark>[];
    final fees = wfState is AdminWorkflowLoaded ? wfState.fees : <Fee>[];

    final filteredStudents = _selectedClass == 'All Classes'
        ? students
        : students.where((s) => s.className == _selectedClass).toList();
    final filteredStudentIds = filteredStudents.map((s) => s.id).toSet();

    final filteredMarks = marks.where((m) {
      return _selectedClass == 'All Classes' || filteredStudentIds.contains(m.studentId);
    }).toList();

    final filteredFees = fees.where((f) {
      final matchesStudent =
          _selectedClass == 'All Classes' || filteredStudentIds.contains(f.studentId);
      final matchesDate = _dateRange == null ||
          (!f.date.isBefore(_dateRange!.start) &&
              !f.date.isAfter(_dateRange!.end.add(const Duration(days: 1))));
      return matchesStudent && matchesDate;
    }).toList();

    final avgAttendance = filteredStudents.isEmpty
        ? 0.0
        : filteredStudents.fold(0.0, (sum, s) => sum + s.attendanceRate) /
            filteredStudents.length;

    final avgMarks = filteredMarks.isEmpty
        ? 0.0
        : filteredMarks.fold(
                0.0,
                (sum, m) =>
                    sum + (m.maxMarks > 0 ? (m.marksObtained / m.maxMarks) * 100 : 0),
              ) /
            filteredMarks.length;

    final passedMarks = filteredMarks
        .where((m) => m.maxMarks > 0 && (m.marksObtained / m.maxMarks) >= 0.35)
        .length;
    final passRate =
        filteredMarks.isEmpty ? 0.0 : (passedMarks / filteredMarks.length) * 100;

    final feesCollected = filteredFees
        .where((f) => f.status == 'Paid')
        .fold(0.0, (sum, f) => sum + f.amount);
    final feesPending = filteredFees
        .where((f) => f.status == 'Pending')
        .fold(0.0, (sum, f) => sum + f.amount);

    // Build chart spots from actual filtered data
    final List<FlSpot> chartSpots = [];
    if (_reportType == 'Academic Performance') {
      final sample = filteredMarks.take(8).toList();
      for (int i = 0; i < sample.length; i++) {
        final pct = sample[i].maxMarks > 0
            ? (sample[i].marksObtained / sample[i].maxMarks) * 100
            : 0.0;
        chartSpots.add(FlSpot(i.toDouble(), pct));
      }
    } else if (_reportType == 'Attendance') {
      final sample = filteredStudents.take(8).toList();
      for (int i = 0; i < sample.length; i++) {
        chartSpots.add(FlSpot(i.toDouble(), sample[i].attendanceRate));
      }
    } else {
      final sample = filteredFees.take(8).toList();
      for (int i = 0; i < sample.length; i++) {
        chartSpots.add(FlSpot(i.toDouble(), sample[i].amount / 1000));
      }
    }

    final classOptions = ['All Classes', ...classes.map((c) => c.name)];
    if (!classOptions.contains(_selectedClass)) {
      _selectedClass = 'All Classes';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Reports'),
        actions: [
          IconButton(
            tooltip: 'Refresh Reports',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<DirectoryCubit>().loadAllData();
              context.read<TeachingCubit>().loadAll();
              context.read<AdminWorkflowCubit>().loadAll();
              context.read<SystemUtilityCubit>().loadSystemData();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filters Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppDropdown<String>(
                            label: 'Report Type',
                            value: _reportType,
                            items: const [
                              DropdownMenuItem(
                                  value: 'Academic Performance',
                                  child: Text('Academic Performance')),
                              DropdownMenuItem(
                                  value: 'Attendance', child: Text('Attendance')),
                              DropdownMenuItem(
                                  value: 'Fees & Payroll',
                                  child: Text('Fees & Payroll')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _reportType = v);
                            },
                          ),
                        ),
                        AppSpacing.horizontalSm,
                        Expanded(
                          child: AppDropdown<String>(
                            label: 'Class',
                            value: _selectedClass,
                            items: classOptions
                                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedClass = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.verticalSm,
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.date_range, size: 18),
                            label: Text(
                              _dateRange == null
                                  ? 'Select Date Range'
                                  : '${DateFormat('dd MMM').format(_dateRange!.start)} - ${DateFormat('dd MMM').format(_dateRange!.end)}',
                            ),
                            onPressed: _pickDateRange,
                          ),
                        ),
                        if (_dateRange != null) ...[
                          AppSpacing.horizontalSm,
                          IconButton(
                            tooltip: 'Clear Date Range',
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _dateRange = null),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.verticalMd,

            // Live Summary Metrics
            Row(
              children: [
                Expanded(
                  child: AppStatCard(
                    title: 'Avg Marks',
                    value: '${avgMarks.toStringAsFixed(1)}%',
                    icon: Icons.school,
                    color: AppColors.primary,
                  ),
                ),
                AppSpacing.horizontalSm,
                Expanded(
                  child: AppStatCard(
                    title: 'Avg Attendance',
                    value: '${avgAttendance.toStringAsFixed(1)}%',
                    icon: Icons.check_circle,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
            AppSpacing.verticalSm,
            Row(
              children: [
                Expanded(
                  child: AppStatCard(
                    title: 'Pass Rate',
                    value: '${passRate.toStringAsFixed(0)}%',
                    icon: Icons.verified,
                    color: AppColors.secondary,
                  ),
                ),
                AppSpacing.horizontalSm,
                Expanded(
                  child: AppStatCard(
                    title: 'Fees Collected',
                    value: '₹${feesCollected.toStringAsFixed(0)}',
                    icon: Icons.payments,
                    color: AppColors.info,
                  ),
                ),
              ],
            ),
            AppSpacing.verticalMd,

            // Dynamic Chart Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_reportType Trend (${_selectedClass})',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    AppSpacing.verticalMd,
                    SizedBox(
                      height: 200,
                      child: chartSpots.isEmpty
                          ? const Center(
                              child: Text(
                                'No data records available for selected filters.',
                                style: TextStyle(color: AppColors.textSecondaryLight),
                              ),
                            )
                          : LineChart(
                              LineChartData(
                                gridData: const FlGridData(show: true),
                                titlesData: const FlTitlesData(
                                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                ),
                                borderData: FlBorderData(show: true),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: chartSpots,
                                    isCurved: true,
                                    color: AppColors.primary,
                                    barWidth: 3,
                                    dotData: const FlDotData(show: true),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.verticalLg,
            AppButton(
              text: 'Generate Report Summary',
              icon: Icons.summarize,
              onPressed: () => _showGeneratedReportDialog(
                context,
                studentCount: filteredStudents.length,
                avgAttendance: avgAttendance,
                avgMarks: avgMarks,
                passRate: passRate,
                feesCollected: feesCollected,
                feesPending: feesPending,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
