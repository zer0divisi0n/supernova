import 'dart:typed_data';

/// Parses "55 aa 00 …" into bytes.
Uint8List hex(String s) => Uint8List.fromList([
  for (final b in s.trim().split(RegExp(r'\s+'))) int.parse(b, radix: 16),
]);
