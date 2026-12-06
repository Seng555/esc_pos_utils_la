# esc_pos_utils_la

Utilities for building ESC/POS command sequences for thermal receipt printers, adapted for
Lao receipts. This is the command layer: it turns text, styles, columns, barcodes and QR codes
into the byte sequences a printer understands. Sending those bytes over Bluetooth, USB or the
network is the job of the companion package
[flutter_pos_printer_platform_la](https://github.com/Seng555/flutter_pos_printer_platform_la).

The original `esc_pos_utils` assumes Latin text throughout. Receipts here are printed in Lao,
so line widths, column layout and font selection need to account for it.

## What is in the package

```
lib/src/generator.dart           the command builder: text, feed, cut, images, rules
lib/src/capability_profile.dart  per printer model capabilities, read from capabilities.json
lib/resources/capabilities.json  the model table
lib/src/commands.dart            ESC/POS instruction constants
lib/src/pos_column.dart          multi column rows such as item, quantity and price
lib/src/pos_styles.dart          bold, underline, size, alignment
lib/src/barcode.dart             barcode helpers
lib/src/qrcode.dart              QR code helpers
lib/src/enums.dart               paper size and font enums
example/main.dart                a receipt that exercises most of it
```

## Use

```dart
final profile = await CapabilityProfile.load();
final generator = Generator(PaperSize.mm80, profile);

var bytes = <int>[];
bytes += generator.text('ຂອບໃຈ', styles: PosStyles(bold: true));
bytes += generator.row([
  PosColumn(text: 'ລາຍການ', width: 6),
  PosColumn(text: 'ມູນຄ່າ', width: 3, styles: PosStyles(align: PosAlign.right)),
  PosColumn(text: 'ຈຳນວນ', width: 3, styles: PosStyles(align: PosAlign.right)),
]);
bytes += generator.cut();
```

`bytes` is what you hand to the platform plugin. Nothing in this package touches a device,
which is why it can be tested without a printer.

## Run the example

```bash
flutter pub get
flutter run example/main.dart
flutter test
```

The test in `test/esc_pos_utils_la_test.dart` covers command generation, so it runs on any
machine.

## Status

- Not published to pub.dev; the package name carries an `_la` suffix to keep it distinct from
  the upstream package while both are in use.
- The API follows `esc_pos_utils`. If you are migrating from it, the imports change and the
  rest of your receipt code should not.
