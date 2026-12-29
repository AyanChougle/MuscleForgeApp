import 'dart:math';

final _random = Random.secure();

/// Unique ID created before saving, so a retry cannot store an entry twice.
String newId() =>
    List.generate(16, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
