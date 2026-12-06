import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/data/models/user.dart';

void main() {
  test('User model builds a full name', () {
    final user = User.fromJson({
      'id': 1, 'username': 'emilys', 'firstName': 'Emily', 'lastName': 'Johnson',
    });
    expect(user.fullName, 'Emily Johnson');
  });
}
