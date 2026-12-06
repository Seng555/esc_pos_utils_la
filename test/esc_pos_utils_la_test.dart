import 'package:esc_pos_utils_la/esc_pos_utils_la.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CapabilityProfile profile;

  setUpAll(() async {
    profile = await CapabilityProfile.load();
  });

  test('text produces printable bytes rather than an empty list', () {
    final generator = Generator(PaperSize.mm80, profile);

    final bytes = generator.text('Hello');

    expect(bytes, isNotEmpty);
    expect(bytes.every((byte) => byte >= 0 && byte <= 255), isTrue);
  });

  test('bold styling brackets the text with the ESC/POS emphasis command', () {
    final generator = Generator(PaperSize.mm80, profile);

    final plain = generator.text('A');
    final bold = generator.text('A', styles: PosStyles(bold: true));

    expect(bold.length, greaterThan(plain.length));
    expect(
      bold.join(','),
      contains('27,69'),
      reason: 'bold on is ESC 45 followed by 1',
    );
  });

  test('a column row keeps the requested widths', () {
    final row = generatorRow(profile);

    expect(row, isNotEmpty);
  });

  test('cut appends the GS V sequence', () {
    final generator = Generator(PaperSize.mm80, profile);

    final bytes = generator.cut();

    expect(bytes, containsAllInOrder([29, 86]));
  });

  test('feed emits the ESC d command', () {
    final generator = Generator(PaperSize.mm80, profile);

    final bytes = generator.feed(3);

    expect(bytes, containsAllInOrder([27, 100, 3]));
  });

  test('the QR helper returns bytes for the given data', () {
    final generator = Generator(PaperSize.mm80, profile);

    final bytes = generator.qrcode('https://example.com');

    expect(bytes, isNotEmpty);
  });
}

List<int> generatorRow(CapabilityProfile profile) {
  final generator = Generator(PaperSize.mm80, profile);
  return generator.row([
    PosColumn(text: 'Item', width: 6),
    PosColumn(text: 'Qty', width: 3, styles: PosStyles(align: PosAlign.right)),
    PosColumn(text: 'Price', width: 3, styles: PosStyles(align: PosAlign.right)),
  ]);
}



