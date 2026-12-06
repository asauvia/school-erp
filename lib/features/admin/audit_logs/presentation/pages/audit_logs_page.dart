import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import 'package:school_erp/features/admin/bloc/system_utility_cubit.dart';

class AuditLogsPage extends StatelessWidget {
  const AuditLogsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('System Audit Logs')),
      body: BlocBuilder<SystemUtilityCubit, SystemUtilityState>(
        builder: (context, state) {
          if (state is SystemUtilityLoading || state is SystemUtilityInitial) {
            return const AppLoading();
          }
          if (state is SystemUtilityFailure) {
            return Center(child: Text('Error loading logs: ${state.message}'));
          }
          final loaded = state as SystemUtilityLoaded;

          return RefreshIndicator(
            onRefresh: () => context.read<SystemUtilityCubit>().loadSystemData(),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: loaded.auditLogs.length,
              itemBuilder: (context, idx) {
                final log = loaded.auditLogs[idx];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.lock_person, color: AppColors.warning),
                    title: Text(log.action),
                    subtitle: Text('User: ${log.user} | Time: ${DateFormat('dd MMM hh:mm a').format(log.timestamp)}'),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
