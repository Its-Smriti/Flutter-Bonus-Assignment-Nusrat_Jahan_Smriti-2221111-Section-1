class StudentModel {
  final int id;
  final String name;
  final String department;
  final double cgpa;

  StudentModel({
    required this.id,
    required this.name,
    required this.department,
    required this.cgpa,
  });

  factory StudentModel.fromMap(Map<String, dynamic> data) {
    final id = data['id'];
    final name = data['name'];
    final department = data['department'];
    final cgpa = data['cgpa'];

    if (id is! num || id.toInt() != id) {
      throw const FormatException('Student ID must be an integer.');
    }
    if (name is! String || department is! String || cgpa is! num) {
      throw const FormatException('Student data has invalid field types.');
    }

    return StudentModel(
      id: id.toInt(),
      name: name,
      department: department,
      cgpa: cgpa.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'department': department, 'cgpa': cgpa};
  }

  @override
  String toString() {
    return "ID: $id , name: $name, dis: $department , CGPA: $cgpa ";
  }
}
