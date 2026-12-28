class Customer {
  const Customer({
    required this.name,
    required this.email,
    required this.verificationStatus,
    required this.rentalCount,
    required this.totalSpend,
  });
  final String name, email, verificationStatus, rentalCount, totalSpend;
}
