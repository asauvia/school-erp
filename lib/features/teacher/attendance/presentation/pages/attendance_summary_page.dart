import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';

class AttendanceSummaryPage extends StatelessWidget {
  final bool isStaff;
  const AttendanceSummaryPage({Key? key, this.isStaff = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Attendance Overview")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    Text('Today\'s Attendance Rates', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    AppSpacing.verticalMd,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text('94.2%', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.success)),
                            Text('Overall Present'),
                          ],
                        ),
                        Column(
                          children: [
                            Text('4.1%', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.error)),
                            Text('Absent rate'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.verticalLg,
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              itemBuilder: (context, idx) {
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.class_, color: AppColors.primary),
                    title: Text('Class ${8 + idx}-A'),
                    subtitle: const Text('Total Strength: 40 Students'),
                    trailing: const Text('92% Attendance', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
