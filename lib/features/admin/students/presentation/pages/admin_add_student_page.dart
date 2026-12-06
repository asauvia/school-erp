import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_widgets.dart';
import '../../../../../data/dummy/dummy_models.dart';
import '../../../../../data/dummy/dummy_school_repository.dart';
import '../../../../../data/dummy/school_repository.dart';

class AdminAddStudentPage extends StatefulWidget {
  final bool isStaff;
  const AdminAddStudentPage({Key? key, this.isStaff = false}) : super(key: key);

  @override
  State<AdminAddStudentPage> createState() => _AdminAddStudentPageState();
}

class _AdminAddStudentPageState extends State<AdminAddStudentPage> {
  final SchoolRepository _repo = DummySchoolRepository();
  int _currentStep = 0;
  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();
  final _formKey3 = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _parentController = TextEditingController();
  final _phoneController = TextEditingController();
  String _gender = 'Male';
  String _className = 'Class 8';
  String _section = 'A';
  final String _rollNo = '12';

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _parentController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    final st = Student(
      id: 'STU102${DateTime.now().millisecondsSinceEpoch % 1000}',
      admissionNumber: 'ADM2026${DateTime.now().millisecondsSinceEpoch % 1000}',
      name: _nameController.text.trim(),
      dob: DateTime.now().subtract(const Duration(days: 3650)),
      gender: _gender,
      className: _className,
      section: _section,
      rollNumber: _rollNo,
      parentName: _parentController.text.trim(),
      parentPhone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      status: 'Active',
      profileImage: 'https://i.pravatar.cc/150?img=22',
    );

    await _repo.createStudent(st);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student created successfully'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Student')),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep == 0 && _formKey1.currentState!.validate()) {
            setState(() => _currentStep++);
          } else if (_currentStep == 1 && _formKey2.currentState!.validate()) {
            setState(() => _currentStep++);
          } else if (_currentStep == 2) {
            if (_formKey3.currentState!.validate()) {
              _submitForm();
            }
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep--);
          } else {
            Navigator.pop(context);
          }
        },
        steps: [
          Step(
            title: const Text('Basic Information'),
            isActive: _currentStep >= 0,
            content: Form(
              key: _formKey1,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Student Full Name',
                    controller: _nameController,
                    validator: (val) => (val == null || val.isEmpty) ? 'Please enter student name' : null,
                  ),
                  AppSpacing.verticalSm,
                  AppDropdown<String>(
                    label: 'Gender',
                    value: _gender,
                    items: const [
                      DropdownMenuItem(value: 'Male', child: Text('Male')),
                      DropdownMenuItem(value: 'Female', child: Text('Female')),
                    ],
                    onChanged: (val) => setState(() => _gender = val!),
                  ),
                ],
              ),
            ),
          ),
          Step(
            title: const Text('Academics'),
            isActive: _currentStep >= 1,
            content: Form(
              key: _formKey2,
              child: Column(
                children: [
                  AppDropdown<String>(
                    label: 'Class',
                    value: _className,
                    items: List.generate(12, (index) {
                      final str = 'Class ${index + 1}';
                      return DropdownMenuItem(value: str, child: Text(str));
                    }),
                    onChanged: (val) => setState(() => _className = val!),
                  ),
                  AppSpacing.verticalSm,
                  AppDropdown<String>(
                    label: 'Section',
                    value: _section,
                    items: const [
                      DropdownMenuItem(value: 'A', child: Text('A')),
                      DropdownMenuItem(value: 'B', child: Text('B')),
                      DropdownMenuItem(value: 'C', child: Text('C')),
                    ],
                    onChanged: (val) => setState(() => _section = val!),
                  ),
                ],
              ),
            ),
          ),
          Step(
            title: const Text('Guardian & Address'),
            isActive: _currentStep >= 2,
            content: Form(
              key: _formKey3,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Guardian Name',
                    controller: _parentController,
                    validator: (val) => (val == null || val.isEmpty) ? 'Enter guardian name' : null,
                  ),
                  AppSpacing.verticalSm,
                  AppTextField(
                    label: 'Guardian Phone Number',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (val) => (val == null || val.length < 10) ? 'Enter valid phone number' : null,
                  ),
                  AppSpacing.verticalSm,
                  AppTextField(
                    label: 'Residential Address',
                    controller: _addressController,
                    validator: (val) => (val == null || val.isEmpty) ? 'Enter home address' : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
