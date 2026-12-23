import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_quest/model/category.dart';

void main() {
  test('categories have readable labels', () {
    expect(Category.food.label, 'Food');
    expect(Category.personalCare.label, 'Personal Care');
    expect(Category.giftsDonations.label, 'Gifts & Donations');
  });

  test('category values include all built-in choices', () {
    expect(Category.values, contains(Category.salary));
    expect(Category.values, contains(Category.other));
  });
}
