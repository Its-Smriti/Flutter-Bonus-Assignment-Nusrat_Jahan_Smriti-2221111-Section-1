import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddStudentsPage extends StatefulWidget {
  const AddStudentsPage({super.key});

  @override
  State<AddStudentsPage> createState() => _AddStudentsPageState();
}

class _AddStudentsPageState extends State<AddStudentsPage> {
  final formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController idController = TextEditingController();
  final TextEditingController cgpaController = TextEditingController();
  final TextEditingController disController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    idController.dispose();
    cgpaController.dispose();
    disController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Student"),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),

      bottomNavigationBar: Container(
        padding: EdgeInsets.all(20),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            foregroundColor: Colors.white,
            backgroundColor: Colors.pink,
          ),
          onPressed: () async {
            if (!formKey.currentState!.validate()) return;

            final studentModel = StudentModel(
              id: int.parse(idController.text.trim()),
              name: nameController.text.trim(),
              department: disController.text.trim(),
              cgpa: double.parse(cgpaController.text.trim()),
            );

            final studentManagementProvider =
                Provider.of<StudentManagementProvider>(context, listen: false);
            try {
              await studentManagementProvider.addStudent(student: studentModel);
            } on Object catch (error) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Could not save student: $error")),
              );
              return;
            }

            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Your data was saved to Firebase")),
            );
            Navigator.of(context).pop();
          },
          child: const Text("Save Student"),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  label: const Text("Student Name"),
                  prefixIcon: const Icon(Icons.person, color: Colors.pink),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Name is required";
                  }
                  if (value.trim().length < 5) {
                    return "Name must be at least 5 letters";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),
              TextFormField(
                controller: idController,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  label: const Text("Student ID"),
                  prefixIcon: const Icon(Icons.person, color: Colors.pink),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),

                validator: (value) {
                  final id = value?.trim() ?? '';
                  if (!RegExp(r'^\d{7}$').hasMatch(id)) {
                    return "ID must be 7 digits";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),
              TextFormField(
                controller: cgpaController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  label: const Text("Student CGPA"),
                  prefixIcon: const Icon(Icons.numbers, color: Colors.pink),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  final cgpa =
                      value == null ? null : double.tryParse(value.trim());
                  if (cgpa == null || !cgpa.isFinite) {
                    return "Enter a valid CGPA";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),
              TextFormField(
                controller: disController,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  label: const Text("Department"),
                  prefixIcon: const Icon(Icons.school, color: Colors.pink),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Department is required";
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
