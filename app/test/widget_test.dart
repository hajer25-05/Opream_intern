import 'package:flutter_test/flutter_test.dart';
import 'package:opream/core/network/json.dart';

void main() {
  test('J.list unwraps common envelopes', () {
    expect(J.list({'data': {'items': [{'id': 1}]}}).length, 1);
    expect(J.list([{'id': 1}, {'id': 2}]).length, 2);
    expect(J.str({'company': {'name': 'Tech'}}, ['company']), 'Tech');
  });
}
