import 'dart:math';

import 'package:uuid/uuid.dart';

final _random = Random.secure();

/// A random UUID v4, made on the phone so an entry keeps one id offline and
/// on the server (a retried sync updates it instead of adding a copy).
String newId() {
  final b = List<int>.generate(16, (_) => _random.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40; // version 4
  b[8] = (b[8] & 0x3f) | 0x80; // RFC 4122 variant
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

/// The same UUID every time for the same [name] (UUID v5), for entries the
/// app derives, like the transaction a recurring bill makes each month:
/// confirming twice, or on two phones, gives one row on the server.
String idFor(String name) =>
    const Uuid().v5(Namespace.url.value, 'masrouf:$name');
