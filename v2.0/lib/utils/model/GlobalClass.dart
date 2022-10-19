// ignore: deprecated_extends_function
import 'package:infixedu/screens/teacher/SubAttendanceHome.dart';

class GlobalDatae extends Function {
  static var absent = 0;
  static var present = 0;
  static var lte = 0;
  static var halfDay = 0;
  static var medical = 0;
  setPresent(int p) {
    present = p;
  }

  addAbsent() {
    absent++;
  }

  addMedical() {
    medical++;
  }

  addLate() {
    lte++;
  }

  addhalfDay() {
    halfDay++;
  }

  addPresent() {
    present++;
  }

  subAbsent() {
    if (absent > 0) absent--;
  }

  subMedical() {
    if (medical > 0) medical--;
  }

  subPrsent() {
    if (present > 0) present--;
  }

  subLate() {
    if (lte > 0) lte--;
  }

  subhalfDay() {
    if (halfDay > 0) halfDay--;
  }

  getAbsent() {
    return absent;
  }

  getPresent() {
    return present;
  }

  getLate() {
    return lte;
  }

  getHalfDay() {
    return halfDay;
  }

  getMedical() {
    return medical;
  }

  setZero() {
    absent = 0;
    present = 0;
    halfDay = 0;
    lte = 0;
    medical = 0;
  }
}
