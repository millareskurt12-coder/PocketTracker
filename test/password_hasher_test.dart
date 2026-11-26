import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_tracker/services/password_hasher.dart';

void main() {
  test('passwords are salted and can be verified', () async {
    final hasher = PasswordHasher();
    final firstHash = await hasher.hash('PocketTracker123');
    final secondHash = await hasher.hash('PocketTracker123');

    expect(firstHash, isNot(secondHash));
    expect(firstHash, startsWith(r'pbkdf2-sha256$100000$'));
    expect(await hasher.verify('PocketTracker123', firstHash), isTrue);
    expect(await hasher.verify('wrong-password', firstHash), isFalse);
  });
}
