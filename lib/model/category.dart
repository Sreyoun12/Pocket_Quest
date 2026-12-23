enum Category {
  food('Food'),
  groceries('Groceries'),
  dining('Dining'),
  shopping('Shopping'),
  transportation('Transportation'),
  fuel('Fuel'),
  housing('Housing'),
  utilities('Utilities'),
  health('Health'),
  education('Education'),
  entertainment('Entertainment'),
  personalCare('Personal Care'),
  insurance('Insurance'),
  travel('Travel'),
  subscriptions('Subscriptions'),
  household('Household'),
  family('Family'),
  pets('Pets'),
  giftsDonations('Gifts & Donations'),
  feesCharges('Fees & Charges'),
  other('Other'),
  salary('Salary'),
  business('Business'),
  freelance('Freelance'),
  investments('Investments'),
  rentalIncome('Rental Income'),
  bonus('Bonus'),
  gift('Gift'),
  refund('Refund');

  const Category(this.label);

  final String label;
}
