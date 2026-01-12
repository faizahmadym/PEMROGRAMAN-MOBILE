class Student {
  final int? id;
  final String nim;
  final String name;
  final String prodi;
  final String angkatan;

  Student({this.id, required this.nim, required this.name, required this.prodi, required this.angkatan});

  Map<String, dynamic> toMap() {
    return {'id': id, 'nim': nim, 'name': name, 'prodi': prodi, 'angkatan': angkatan};
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'],
      nim: map['nim'],
      name: map['name'],
      prodi: map['prodi'],
      angkatan: map['angkatan'],
    );
  }
}