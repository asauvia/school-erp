import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import 'package:school_erp/features/admin/bloc/system_utility_cubit.dart';

class AuditLogsPage extends StatefulWidget {
  const AuditLogsPage({super.key});

  @override
  State<AuditLogsPage> createState() => _AuditLogsPageState();
}

class _AuditLogsPageState extends State<AuditLogsPage> {
  String _searchQuery = '';
  String _roleFilter = 'All';
  String _dateFilter = 'All Time';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SystemUtilityCubit>().loadSystemData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Audit Logs'),
        actions: [
          IconButton(
            tooltip: 'Refresh Logs',
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<SystemUtilityCubit>().loadSystemData(),
          ),
        ],
      ),
      body: BlocBuilder<SystemUtilityCubit, SystemUtilityState>(
        builder: (context, state) {
          if (state is SystemUtilityLoading || state is SystemUtilityInitial) {
            return const AppLoading();
          }
          if (state is SystemUtilityFailure) {
            return Center(child: Text('Error loading logs: ${state.message}'));
          }
          final loaded = state as SystemUtilityLoaded;
          final now = DateTime.now();

          final filteredLogs = loaded.auditLogs.where((log) {
            final q = _searchQuery.trim().toLowerCase();
            final matchesSearch = q.isEmpty ||
                log.action.toLowerCase().contains(q) ||
                log.user.toLowerCase().contains(q);

            final matchesRole = _roleFilter == 'All' ||
                log.user.toLowerCase().contains(_roleFilter.toLowerCase());

            bool matchesDate = true;
            if (_dateFilter == 'Today') {
              matchesDate = log.timestamp.year == now.year &&
                  log.timestamp.month == now.month &&
                  log.timestamp.day == now.day;
            } else if (_dateFilter == 'Last 7 Days') {
              matchesDate = log.timestamp.isAfter(now.subtract(const Duration(days: 7)));
            }

            return matchesSearch && matchesRole && matchesDate;
          }).toList();

          return RefreshIndicator(
            onRefresh: () => context.read<SystemUtilityCubit>().loadSystemData(),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search actions or users...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: AppRadius.radiusMd),
                      isDense: true,
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                  AppSpacing.verticalSm,
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ...['All', 'Admin', 'Principal', 'System', 'Teacher', 'Staff'].map((role) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(role),
                              selected: _roleFilter == role,
                              onSelected: (_) => setState(() => _roleFilter = role),
                            ),
                          );
                        }),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: _dateFilter,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: 'All Time', child: Text('All Time')),
                            DropdownMenuItem(value: 'Today', child: Text('Today')),
                            DropdownMenuItem(value: 'Last 7 Days', child: Text('Last 7 Days')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _dateFilter = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.verticalSm,
                  Expanded(
                    child: filteredLogs.isEmpty
                        ? const AppEmptyState(
                            title: 'No audit logs found',
                            message: 'Try adjusting your search or filter criteria.',
                          )
                        : ListView.builder(
                            itemCount: filteredLogs.length,
                            itemBuilder: (context, idx) {
                              final log = filteredLogs[idx];
                              return Card(
                                child: ListTile(
                                  leading: const Icon(Icons.lock_person, color: AppColors.warning),
                                  title: Text(log.action),
                                  subtitle: Text(
                                    'User: ${log.user} | Time: ${DateFormat('dd MMM yyyy, hh:mm a').format(log.timestamp)}',
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
