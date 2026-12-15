import 'package:flutter_test/flutter_test.dart';
import 'package:nexora_gaming_admin_app/admin_helpers.dart';

void main() {
  test('AdminHelpers checks privileged roles and formats INR', () {
    expect(AdminHelpers.isPrivilegedRole('admin'), isTrue);
    expect(AdminHelpers.isPrivilegedRole('moderator'), isTrue);
    expect(AdminHelpers.isPrivilegedRole('customer'), isFalse);
    expect(AdminHelpers.formatInr(159990), contains('1,59,990'));
  });
}
