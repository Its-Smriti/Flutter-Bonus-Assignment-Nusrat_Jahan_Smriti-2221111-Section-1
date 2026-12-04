import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/screens/add_students_page.dart';
import 'package:aut_cse464_class_project/widgets/student_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StudentEditDialog extends StatefulWidget {
  const StudentEditDialog({
    super.key,
    required this.student,
    required this.onUpdate,
  });

  final StudentModel student;
  final Future<void> Function(StudentModel student) onUpdate;

  @override
  State<StudentEditDialog> createState() => _StudentEditDialogState();
}

class _StudentEditDialogState extends State<StudentEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _department;
  late double _cgpa;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _name = widget.student.name;
    _department = widget.student.department;
    _cgpa = widget.student.cgpa;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isSaving = true);
    final updatedStudent = StudentModel(
      id: widget.student.id,
      name: _name,
      department: _department,
      cgpa: _cgpa,
    );
    final messenger = ScaffoldMessenger.of(context);

    try {
      await widget.onUpdate(updatedStudent);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      messenger.showSnackBar(
        SnackBar(content: Text("Could not update student: $error")),
      );
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text("Student updated successfully!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Update Student (ID: ${widget.student.id})"),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('student-name'),
                initialValue: widget.student.name,
                enabled: !_isSaving,
                decoration: const InputDecoration(labelText: "Student Name"),
                onSaved: (value) => _name = value!.trim(),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Name is required";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const ValueKey('student-department'),
                initialValue: widget.student.department,
                enabled: !_isSaving,
                decoration: const InputDecoration(labelText: "Department"),
                onSaved: (value) => _department = value!.trim(),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Department is required";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const ValueKey('student-cgpa'),
                initialValue: widget.student.cgpa.toString(),
                enabled: !_isSaving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: "CGPA"),
                onSaved: (value) => _cgpa = double.parse(value!.trim()),
                validator: (value) {
                  final cgpa =
                      value == null ? null : double.tryParse(value.trim());
                  if (cgpa == null || !cgpa.isFinite) {
                    return "Enter a valid CGPA";
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pink,
            foregroundColor: Colors.white,
          ),
          onPressed: _isSaving ? null : _save,
          child:
              _isSaving
                  ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : const Text("Update"),
        ),
      ],
    );
  }
}

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  late StudentManagementProvider studentManagementProvider;

  @override
  void initState() {
    super.initState();
    studentManagementProvider = Provider.of<StudentManagementProvider>(
      context,
      listen: false,
    );
  }

  void _openAddStudentPage() {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const AddStudentsPage()));
  }

  // UPDATE: স্টুডেন্টের তথ্য এডিট করার ডায়ালগ
  void _showEditDialog(StudentModel student) {
    showDialog<void>(
      context: context,
      builder:
          (_) => StudentEditDialog(
            student: student,
            onUpdate:
                (updatedStudent) => studentManagementProvider.updateStudent(
                  student: updatedStudent,
                ),
          ),
    );
  }

  // DELETE: স্টুডেন্ট ডিলিট করার ফাংশন
  Future<void> _deleteStudent(int id) async {
    try {
      await studentManagementProvider.deleteStudent(id: id);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not delete student: $error")),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Student deleted from Firebase")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        title: const Text("Student List (Firebase Stream)"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddStudentPage,
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      // StreamBuilder ব্যবহার করে Firebase থেকে রিয়েল-টাইম ডেটা দেখানো হচ্ছে
      body: StreamBuilder<List<StudentModel>>(
        stream: studentManagementProvider.studentsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Could not load students: ${snapshot.error}'),
            );
          }

          final students = snapshot.data ?? [];

          if (students.isEmpty) {
            return const Center(
              child: Text("No students found in Firebase. Add one!"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              return Stack(
                alignment: Alignment.centerRight,
                children: [
                  StudentCard(student: student),
                  Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          tooltip: "Edit Student",
                          onPressed: () => _showEditDialog(student),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          tooltip: "Delete Student",
                          onPressed: () => _deleteStudent(student.id),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
