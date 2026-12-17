import 'package:flutter/material.dart';
import 'package:festive_fx/festive_fx.dart';

void main() {
  final effect = ValueNotifier(SeasonalType.snow);
  runApp(MaterialApp(
      home: Scaffold(
          backgroundColor: const Color(0xff132448),
          body: ValueListenableBuilder(
              valueListenable: effect,
              builder: (_, value, child) => SeasonalOverlay(
                  type: value,
                  child: Center(
                      child: FilledButton(
                          onPressed: () => effect.value = SeasonalType.values[
                              (value.index + 1) % SeasonalType.values.length],
                          child: Text('${value.name} · Next effect'))))))));
}
