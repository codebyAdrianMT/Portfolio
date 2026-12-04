import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/widgets/cursor.dart';

void main() {
  test('the cursor starts visible and can be hidden and shown again', () {
    final controller = CursorController();
    addTearDown(controller.dispose);
    expect(controller.hidden.value, isFalse);
    var calls = 0;
    controller.hidden.addListener(() => calls++);
    controller.hidden.value = true;
    controller.hidden.value = false;
    expect(controller.hidden.value, isFalse);
    expect(calls, 2);
  });
}
