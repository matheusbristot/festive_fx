# Festive FX

Add seasonal animations to a Flutter screen without intercepting taps. The overlay respects the system's reduced motion setting.

```dart
import 'package:festive_fx/festive_fx.dart';

SeasonalOverlay(
  effect: SeasonalEffect.hearts,
  child: myScreen,
)
```

Choose snow for Christmas, confetti for New Year, hearts for Valentine's Day or bats for Halloween. Use a child with finite dimensions. Set `enabled: false` outside the event window. Your app controls dates and locale.

Run `flutter test` to check the package. See [the example](example/lib/main.dart) for switching effects.

MIT © 2026 Matheus Bristot. Include the [license](LICENSE) when redistributing.
