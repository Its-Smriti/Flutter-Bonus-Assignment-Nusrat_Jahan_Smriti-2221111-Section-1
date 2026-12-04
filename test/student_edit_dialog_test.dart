import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/screens/student_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('saving student edits closes without a framework assertion', (
    tester,
  ) async {
    final savedStudents = <StudentModel>[];
    final student = StudentModel(
      id: 2221111,
      name: 'Smriti Jahan',
      department: 'CSE',
      cgpa: 3.75,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder:
              (context) => Scaffold(
                body: ElevatedButton(
                  onPressed:
                      () => showDialog<void>(
                        context: context,
                        builder:
                            (_) => StudentEditDialog(
                              student: student,
                              onUpdate: (updatedStudent) async {
                                savedStudents.add(updatedStudent);
                              },
                            ),
                      ),
                  child: const Text('Open editor'),
                ),
              ),
        ),
      ),
    );

    await tester.tap(find.text('Open editor'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('student-name')),
      'Updated Student',
    );
    await tester.enterText(
      find.byKey(const ValueKey('student-department')),
      'Software Engineering',
    );
    await tester.enterText(find.byKey(const ValueKey('student-cgpa')), '3.9');

    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();

    expect(savedStudents, hasLength(1));
    expect(savedStudents.single.name, 'Updated Student');
    expect(savedStudents.single.department, 'Software Engineering');
    expect(savedStudents.single.cgpa, 3.9);
    expect(tester.takeException(), isNull);
  });
}
