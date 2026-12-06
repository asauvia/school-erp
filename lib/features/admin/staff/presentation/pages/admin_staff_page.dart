import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../../../data/dummy/dummy_school_repository.dart';
import '../../../../../data/dummy/school_repository.dart';

class AdminStaffPage extends StatefulWidget {
  const AdminStaffPage({Key? key}) : super(key: key);

  @override
  State<AdminStaffPage> createState() => _AdminStaffPageState();
}

class _AdminStaffPageState extends State<AdminStaffPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  bool _loading = true;
  List<Staff> _staffList = [];

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    final list = await _repo.getStaffList();
    if (mounted) {
      setState(() {
        _staffList = list;
        _loading = false;
      });
    }
  }

  void _managePermissions(Staff staff) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Manage Permissions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  Text(staff.name, style: const TextStyle(color: AppColors.textSecondaryLight)),
                  const Divider(),
                  ...staff.permissions.keys.map((perm) {
                    final value = staff.permissions[perm] ?? false;
                    return CheckboxListTile(
                      title: Text(perm),
                      value: value,
                      onChanged: (val) async {
                        final updatedPerms = Map<String, bool>.from(staff.permissions);
                        updatedPerms[perm] = val ?? false;
                        final updatedStaff = staff.copyWith(permissions: updatedPerms);
                        
                        await _repo.updateStaff(updatedStaff);
                        setModalState(() {
                          staff = updatedStaff;
                        });
                        _loadStaff();
                      },
                    );
                  }).toList(),
                  AppSpacing.verticalMd,
                  AppButton(text: 'Close', onPressed: () => Navigator.pop(context)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staff Directory')),
      body: _loading
          ? const AppLoading()
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _staffList.length,
              itemBuilder: (context, idx) {
                final staff = _staffList[idx];
                return Card(
                  child: ListTile(
                    leading: AppAvatar(imageUrl: staff.profileImage, name: staff.name, radius: 20),
                    title: Text(staff.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${staff.department} - ${staff.designation}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppStatusBadge(label: staff.status, status: staff.status),
                        IconButton(
                          icon: const Icon(Icons.security, color: AppColors.primary),
                          onPressed: () => _managePermissions(staff),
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
