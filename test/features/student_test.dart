import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/features/student/student.dart';
import 'package:masrouf/features/transactions/categories.dart';

void main() {
  test('student budget keeps 10% of the allowance', () {
    expect(studentBudget(200000).values.fold(0, (a, b) => a + b), 180000);
    expect(allowance(200000, 5).category, 'other_income');
  });

  test('student categories are database seed keys', () {
    expect(expenseCategories, containsAll(studentBudget(200000).keys));
    expect(incomeCategories, contains(allowance(200000, 5).category));
  });
}
