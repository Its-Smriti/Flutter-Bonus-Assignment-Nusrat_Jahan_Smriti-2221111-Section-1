import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:flutter/material.dart';

class StudentManagementProvider with ChangeNotifier {
  StudentManagementProvider({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _students = (firestore ?? FirebaseFirestore.instance).collection(
        'students',
      ) {
    _listenForStudents();
  }

  final FirebaseFirestore _firestore;
  final CollectionReference<Map<String, dynamic>> _students;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  List<StudentModel> studentList = [];
  bool isLoading = true;
  Object? loadError;

  Stream<List<StudentModel>> get studentsStream {
    return _students.snapshots().map(
      (snapshot) =>
          snapshot.docs
              .map((document) => StudentModel.fromMap(document.data()))
              .toList(),
    );
  }

  void _listenForStudents() {
    isLoading = true;
    loadError = null;
    notifyListeners();

    _subscription = _students.snapshots().listen(
      (snapshot) {
        try {
          studentList =
              snapshot.docs
                  .map((document) => StudentModel.fromMap(document.data()))
                  .toList();
          isLoading = false;
          loadError = null;
          notifyListeners();
        } on Object catch (error) {
          isLoading = false;
          loadError = error;
          notifyListeners();
        }
      },
      onError: (Object error) {
        isLoading = false;
        loadError = error;
        notifyListeners();
      },
    );
  }

  Future<void> addStudent({required StudentModel student}) async {
    final document = _students.doc(student.id.toString());

    await _firestore.runTransaction((transaction) async {
      final existingStudent = await transaction.get(document);
      if (existingStudent.exists) {
        throw Exception('A student with ID ${student.id} already exists.');
      }

      transaction.set(document, student.toMap());
    });
  }

  Future<void> updateStudent({required StudentModel student}) async {
    final document = _students.doc(student.id.toString());
    await document.update(student.toMap());
  }

  Future<void> deleteStudent({required int id}) async {
    final document = _students.doc(id.toString());
    await document.delete();
  }

  void printStudentList() {
    print(studentList);
  }

  void retryLoading() {
    _subscription?.cancel();
    _listenForStudents();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
