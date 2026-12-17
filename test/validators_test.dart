import 'package:flutter_test/flutter_test.dart';
import 'package:assignment_tracker/utils/validators.dart';

void main() {
  group('Email validator', () {
    test('UT-01 rejects empty email', () {
      expect(Validators.email(''), 'Email is required');
    });

    test('UT-02 rejects invalid email format', () {
      expect(Validators.email('student.upsi'), 'Invalid email format');
    });

    test('UT-03 accepts valid email', () {
      expect(Validators.email('student@siswa.upsi.edu.my'), isNull);
    });
  });

  group('Password validator', () {
    test('UT-04 rejects empty password', () {
      expect(Validators.password(''), 'Password is required');
    });

    test('UT-05 rejects password shorter than 6 characters', () {
      expect(Validators.password('abc12'), 'Invalid password');
    });

    test('UT-06 accepts 6 character password', () {
      expect(Validators.password('abc123'), isNull);
    });
  });
}