import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/features/student/student.dart';

void main() {
  test('student budget keeps 10% of the allowance', () {
    expect(studentBudget(200000).values.fold(0, (a, b) => a + b), 180000);
    expect(allowance(200000, 5).category, 'scholarship');
  });
}
