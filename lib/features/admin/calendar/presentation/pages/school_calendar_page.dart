import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import 'package:school_erp/features/admin/bloc/system_utility_cubit.dart';

class SchoolCalendarPage extends StatelessWidget {
  const SchoolCalendarPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('School Calendar')),
      body: BlocBuilder<SystemUtilityCubit, SystemUtilityState>(
        builder: (context, state) {
          if (state is SystemUtilityLoading || state is SystemUtilityInitial) {
            return const AppLoading();
          }
          if (state is SystemUtilityFailure) {
            return Center(child: Text('Error loading calendar: ${state.message}'));
          }
          final loaded = state as SystemUtilityLoaded;

          return RefreshIndicator(
            onRefresh: () => context.read<SystemUtilityCubit>().loadSystemData(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text(
                  DateFormat('MMMM yyyy').format(DateTime.now()),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                AppSpacing.verticalMd,
                if (loaded.calendarEvents.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Text('No academic events or holidays registered this month.'),
                    ),
                  ),
                ...loaded.calendarEvents.map((evt) {
                  Color avatarBg = AppColors.primaryLight;
                  IconData icon = Icons.event;
                  if (evt.category == 'Holiday') {
                    avatarBg = AppColors.error.withOpacity(0.2);
                    icon = Icons.celebration;
                  } else if (evt.category == 'Exam') {
                    avatarBg = AppColors.warning.withOpacity(0.2);
                    icon = Icons.edit_calendar;
                  }

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: avatarBg,
                        child: Icon(icon, color: AppColors.primary),
                      ),
                      title: Text(evt.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${DateFormat('dd MMMM yyyy').format(evt.date)}\n${evt.content}'),
                    ),
                  );
                }).toList(),
              ],
            ),
          );
        },
      ),
    );
  }
}
