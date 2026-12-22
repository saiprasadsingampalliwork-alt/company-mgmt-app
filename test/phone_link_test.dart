import 'package:eswari_connects/widgets/connects_phone.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('phone links keep a leading plus and drop everything else', () {
    expect(phoneLaunchUri('+91 98765-43210')?.toString(), 'tel:+919876543210');
    expect(phoneLaunchUri('90000 00003')?.toString(), 'tel:9000000003');
    expect(phoneLaunchUri('No phone'), isNull);
    expect(phoneLaunchUri('—'), isNull);
  });
}
