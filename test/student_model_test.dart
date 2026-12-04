import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('StudentModel converts Firestore data to and from a map', () {
    final student = StudentModel(
      id: 2221111,
      name: 'Smriti Jahan',
      department: 'CSE',
      cgpa: 3.75,
    );

    expect(StudentModel.fromMap(student.toMap()).toMap(), student.toMap());
  });

  test(
    'StudentModel rejects incomplete or incorrectly typed Firestore data',
    () {
      expect(
        () => StudentModel.fromMap({'id': '2221111'}),
        throwsFormatException,
      );
    },
  );
}
