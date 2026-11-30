class DemoAccount {
  const DemoAccount._();

  static const email = 'kapten@apexfutsal.id';
  static const password = 'Apex123!';
  static const displayName = 'Kapten Demo';

  static bool matches({required String identifier, required String password}) {
    return identifier.trim().toLowerCase() == email &&
        password == DemoAccount.password;
  }
}
