class Role {
  String? name;
  String? id;
  Role({this.name, this.id});

  static List<Role> rolesList = [
    //Role(name: 'Super admin', id: '1'),
    Role(name: 'Student', id: '2'),
    Role(name: 'Parents', id: '3'),
    Role(name: 'Teacher', id: '4'),
    Role(name: 'Admin', id: '5'),
    Role(name: 'Accountant', id: '6'),
    Role(name: 'Receptionist', id: '7'),
    Role(name: 'Librarian', id: '8'),
    Role(name: 'Principal', id: '9'),
  ];
}
