import 'dummy_models.dart';

class LocalDatabase {
  static final LocalDatabase _instance = LocalDatabase._internal();
  factory LocalDatabase() => _instance;
  LocalDatabase._internal() {
    _initData();
  }

  late List<Student> students;
  late List<Teacher> teachers;
  late List<Staff> staffList;
  late List<ClassEntity> classes;
  late List<SubjectEntity> subjects;
  late List<Attendance> attendanceRecords;
  late List<Homework> homeworks;
  late List<Exam> exams;
  late List<Mark> marks;
  late List<Fee> fees;
  late List<Notice> notices;
  late List<Leave> leaves;
  late List<TeacherSalary> teacherSalaries;
  late List<AuditLog> auditLogs;

  void _initData() {
    // 1. Subjects
    subjects = [
      const SubjectEntity(id: 'SUB1', name: 'Mathematics', code: 'MATH101'),
      const SubjectEntity(id: 'SUB2', name: 'Science', code: 'SCI101'),
      const SubjectEntity(id: 'SUB3', name: 'English', code: 'ENG101'),
      const SubjectEntity(id: 'SUB4', name: 'Hindi', code: 'HIN101'),
      const SubjectEntity(id: 'SUB5', name: 'Social Science', code: 'SOC101'),
      const SubjectEntity(id: 'SUB6', name: 'Computer', code: 'COMP101'),
      const SubjectEntity(id: 'SUB7', name: 'Physics', code: 'PHY101'),
      const SubjectEntity(id: 'SUB8', name: 'Chemistry', code: 'CHEM101'),
      const SubjectEntity(id: 'SUB9', name: 'Biology', code: 'BIO101'),
    ];

    // 2. Classes
    classes = List.generate(12, (index) {
      final classNum = index + 1;
      return ClassEntity(
        id: 'CLS$classNum',
        name: 'Class $classNum',
        sections: const ['A', 'B', 'C'],
        subjects: classNum > 10 
          ? const ['Physics', 'Chemistry', 'Mathematics', 'Biology', 'English']
          : const ['Mathematics', 'Science', 'English', 'Hindi', 'Social Science', 'Computer'],
      );
    });

    // 3. Students
    final firstNames = ['Rahul', 'Amit', 'Priya', 'Neha', 'Arjun', 'Aanya', 'Karan', 'Sneha', 'Rohan', 'Ananya'];
    final lastNames = ['Sharma', 'Kumar', 'Singh', 'Gupta', 'Verma', 'Patel', 'Mehta', 'Reddy', 'Joshi', 'Choudhury'];
    
    students = List.generate(35, (index) {
      final fn = firstNames[index % firstNames.length];
      final ln = lastNames[(index + 3) % lastNames.length];
      final classNum = (index % 12) + 1;
      final section = ['A', 'B', 'C'][index % 3];
      
      return Student(
        id: 'STU102${index + 1}',
        admissionNumber: 'ADM2026${100 + index}',
        name: '$fn $ln',
        dob: DateTime(2010 + (index % 5), (index % 12) + 1, (index % 28) + 1),
        gender: index % 2 == 0 ? 'Male' : 'Female',
        className: 'Class $classNum',
        section: section,
        rollNumber: '${(index % 15) + 1}',
        parentName: '$fn Parent',
        parentPhone: '98765432${index.toString().padLeft(2, '0')}',
        address: 'Sector ${10 + index}, Noida, UP, India',
        status: index == 34 ? 'Inactive' : 'Active',
        profileImage: 'https://i.pravatar.cc/150?img=${index + 1}',
        attendanceRate: 85.0 + (index % 15),
      );
    });

    // 4. Teachers
    teachers = [
      const Teacher(
        id: 'TCH01',
        name: 'Amit Sharma',
        email: 'teacher@school.com',
        mobile: '9898989801',
        qualification: 'M.Sc. Mathematics, B.Ed.',
        experience: '8 Years',
        department: 'Academics',
        designation: 'Senior Teacher',
        subjects: ['Mathematics'],
        assignedClasses: ['Class 8-A', 'Class 9-A', 'Class 10-B'],
        status: 'Active',
        profileImage: 'https://i.pravatar.cc/150?img=60',
      ),
      const Teacher(
        id: 'TCH02',
        name: 'Sunita Verma',
        email: 'sunita@school.com',
        mobile: '9898989802',
        qualification: 'M.Sc. Physics, M.Ed.',
        experience: '12 Years',
        department: 'Academics',
        designation: 'HOD Science',
        subjects: ['Physics', 'Science'],
        assignedClasses: ['Class 11-A', 'Class 12-A', 'Class 8-A'],
        status: 'Active',
        profileImage: 'https://i.pravatar.cc/150?img=49',
      ),
      const Teacher(
        id: 'TCH03',
        name: 'Vikram Choudhury',
        email: 'vikram@school.com',
        mobile: '9898989803',
        qualification: 'M.A. English, B.Ed.',
        experience: '5 Years',
        department: 'Academics',
        designation: 'Teacher',
        subjects: ['English'],
        assignedClasses: ['Class 8-A', 'Class 9-B', 'Class 10-A'],
        status: 'Active',
        profileImage: 'https://i.pravatar.cc/150?img=53',
      ),
    ];

    // Add extra 7 teachers to meet requirement of 10+
    for (int i = 4; i <= 11; i++) {
      teachers.add(
        Teacher(
          id: 'TCH${i.toString().padLeft(2, '0')}',
          name: 'Teacher $i',
          email: 'teacher$i@school.com',
          mobile: '98989898${i.toString().padLeft(2, '0')}',
          qualification: 'M.A./M.Sc., B.Ed.',
          experience: '$i Years',
          department: 'Academics',
          designation: 'Teacher',
          subjects: [subjects[i % subjects.length].name],
          assignedClasses: ['Class ${8 + (i % 5)}-A'],
          status: 'Active',
          profileImage: 'https://i.pravatar.cc/150?img=${50 + i}',
        ),
      );
    }

    // 5. Staff List
    staffList = [
      const Staff(
        id: 'STF01',
        name: 'Raj Accounts',
        email: 'staff@school.com',
        mobile: '9797979701',
        department: 'Accounts',
        designation: 'Accountant',
        status: 'Active',
        profileImage: 'https://i.pravatar.cc/150?img=12',
        permissions: {
          'Student Management': false,
          'Fee Management': true,
          'Reports': true,
        },
      ),
      const Staff(
        id: 'STF02',
        name: 'Karan Office',
        email: 'karan@school.com',
        mobile: '9797979702',
        department: 'Office',
        designation: 'Office Admin Assistant',
        status: 'Active',
        profileImage: 'https://i.pravatar.cc/150?img=11',
        permissions: {
          'Student Management': true,
          'Fee Management': false,
          'Reports': false,
        },
      ),
    ];

    for (int i = 3; i <= 9; i++) {
      staffList.add(
        Staff(
          id: 'STF${i.toString().padLeft(2, '0')}',
          name: 'Staff Member $i',
          email: 'staff$i@school.com',
          mobile: '97979797${i.toString().padLeft(2, '0')}',
          department: i % 2 == 0 ? 'Administration' : 'HR',
          designation: 'Officer',
          status: 'Active',
          profileImage: 'https://i.pravatar.cc/150?img=${20 + i}',
          permissions: const {
            'Student Management': true,
            'Fee Management': true,
            'Reports': true,
          },
        ),
      );
    }

    // 6. Attendance records (Initial blank/present simulation)
    attendanceRecords = [];

    // 7. Homework
    homeworks = [
      Homework(
        id: 'HW01',
        title: 'Algebra Exercise 3.2',
        description: 'Complete all questions of exercise 3.2 on polynomials.',
        subject: 'Mathematics',
        className: 'Class 8',
        section: 'A',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        status: 'Active',
      ),
      Homework(
        id: 'HW02',
        title: 'Physics Lab Report',
        description: 'Submit report on pendulum experiments.',
        subject: 'Physics',
        className: 'Class 8',
        section: 'A',
        dueDate: DateTime.now().subtract(const Duration(days: 2)),
        status: 'Overdue',
      ),
    ];

    // 8. Exams
    exams = [
      Exam(
        id: 'EX01',
        name: 'Mid-Term Examination',
        className: 'Class 8',
        subjects: const ['Mathematics', 'Science', 'English'],
        date: DateTime.now().add(const Duration(days: 15)),
        status: 'Upcoming',
      ),
      Exam(
        id: 'EX02',
        name: 'First Unit Test',
        className: 'Class 8',
        subjects: const ['Mathematics', 'Science', 'English'],
        date: DateTime.now().subtract(const Duration(days: 30)),
        status: 'Completed',
      ),
    ];

    // 9. Marks
    marks = [];

    // 10. Fees
    fees = List.generate(10, (index) {
      return Fee(
        id: 'FEE${100 + index}',
        studentId: students[index].id,
        type: 'Tution Fee',
        amount: 15000,
        paymentMode: 'UPI',
        transactionId: 'TXN8930492${index}84',
        date: DateTime.now().subtract(Duration(days: index * 5)),
        status: index % 3 == 0 ? 'Pending' : 'Paid',
      );
    });

    // 11. Notices
    notices = [
      Notice(
        id: 'NT01',
        title: 'Independence Day Celebration',
        content: 'Flag hoisting ceremony will begin tomorrow at 8:00 AM. Dress code is pure white.',
        category: 'Event',
        targetRole: 'all',
        date: DateTime.now().subtract(const Duration(hours: 4)),
      ),
      Notice(
        id: 'NT02',
        title: 'Term-1 Fee Submission Reminder',
        content: 'Please submit pending Term-1 fee by the end of this week to avoid late fee charges.',
        category: 'Fee',
        targetRole: 'all',
        date: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];

    // 12. Leaves
    leaves = [
      Leave(
        id: 'LV01',
        userId: 'TCH02',
        userName: 'Sunita Verma',
        role: 'Teacher',
        leaveType: 'Sick Leave',
        startDate: DateTime.now().add(const Duration(days: 2)),
        endDate: DateTime.now().add(const Duration(days: 4)),
        reason: 'Suffering from severe viral fever.',
        status: 'Pending',
      ),
      Leave(
        id: 'LV02',
        userId: 'TCH01',
        userName: 'Amit Sharma',
        role: 'Teacher',
        leaveType: 'Casual Leave',
        startDate: DateTime.now().subtract(const Duration(days: 6)),
        endDate: DateTime.now().subtract(const Duration(days: 5)),
        reason: 'Attending family function out of station.',
        status: 'Approved',
      ),
      Leave(
        id: 'LV03',
        userId: 'STF01',
        userName: 'Raj Accounts',
        role: 'Staff',
        leaveType: 'Personal Leave',
        startDate: DateTime.now().subtract(const Duration(days: 12)),
        endDate: DateTime.now().subtract(const Duration(days: 11)),
        reason: 'Personal bank & documentation work.',
        status: 'Rejected',
      ),
    ];

    // 13. Teacher Salaries
    teacherSalaries = [
      TeacherSalary(
        id: 'SAL20261201',
        teacherId: 'TCH01',
        teacherName: 'Amit Sharma',
        designation: 'Senior Teacher',
        month: 'December 2026',
        basicSalary: 48000,
        allowances: 7000,
        deductions: 2500,
        status: 'Pending',
        paymentMode: 'Bank Transfer',
        remarks: 'December payroll cycle',
      ),
      TeacherSalary(
        id: 'SAL20261101',
        teacherId: 'TCH01',
        teacherName: 'Amit Sharma',
        designation: 'Senior Teacher',
        month: 'November 2026',
        basicSalary: 48000,
        allowances: 7000,
        deductions: 2500,
        status: 'Paid',
        paymentMode: 'Bank Transfer',
        slipGenerated: true,
        transactionId: 'PAY2026110198',
        paidDate: DateTime(2026, 11, 30),
        remarks: 'Credited to HDFC ****4821',
      ),
      TeacherSalary(
        id: 'SAL20261001',
        teacherId: 'TCH01',
        teacherName: 'Amit Sharma',
        designation: 'Senior Teacher',
        month: 'October 2026',
        basicSalary: 48000,
        allowances: 9000,
        deductions: 2500,
        status: 'Paid',
        paymentMode: 'Bank Transfer',
        slipGenerated: true,
        transactionId: 'PAY2026100145',
        paidDate: DateTime(2026, 10, 31),
        remarks: 'Includes festival allowance',
      ),
      TeacherSalary(
        id: 'SAL20261202',
        teacherId: 'TCH02',
        teacherName: 'Sunita Verma',
        designation: 'HOD Science',
        month: 'December 2026',
        basicSalary: 58000,
        allowances: 8500,
        deductions: 3200,
        status: 'Paid',
        paymentMode: 'Bank Transfer',
        slipGenerated: true,
        transactionId: 'PAY2026120211',
        paidDate: DateTime(2026, 12, 1),
        remarks: 'Credited on time',
      ),
      TeacherSalary(
        id: 'SAL20261203',
        teacherId: 'TCH03',
        teacherName: 'Vikram Choudhury',
        designation: 'Teacher',
        month: 'December 2026',
        basicSalary: 40000,
        allowances: 5000,
        deductions: 1800,
        status: 'Pending',
        paymentMode: 'UPI',
        remarks: 'Awaiting approval',
      ),
    ];

    // 14. Audit Logs
    auditLogs = [
      AuditLog(
        id: 'AL01',
        user: 'admin@school.com',
        action: 'System initialized and default database loaded.',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ];
  }
}
