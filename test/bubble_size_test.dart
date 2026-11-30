import 'package:expensy/widgets/home/account_circles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bubble size follows balance share of the biggest', () {
    final big = bubbleRadiusForRatio(1);
    final half = bubbleRadiusForRatio(0.5);
    // Half the balance = half the area.
    expect((half * half) / (big * big), closeTo(0.5, 0.001));
    // 15,000 / 4,192.69 / 555 / 2.07 as shares of the biggest.
    final r = [15000, 4192.69, 555, 2.07]
        .map((b) => bubbleRadiusForRatio(b / 15000))
        .toList();
    expect(r[0] > r[1] && r[1] >= r[2] && r[2] >= r[3], true);
    expect(r[3], kBubbleMinRadius);
  });
}
