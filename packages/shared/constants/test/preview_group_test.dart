import 'package:constants/constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all group values are unique', () {
    expect(PreviewGroup.values.toSet().length, PreviewGroup.values.length);
  });
}
