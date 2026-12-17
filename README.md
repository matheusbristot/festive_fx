# Festive FX

Add seasonal animations to a Flutter screen without intercepting taps. The overlay respects the system's reduced motion setting.

**[Explore the Brazilian banking demo](docs/index.html)** · Try all six effects and generate a Flutter snippet.

```dart
import 'package:festive_fx/festive_fx.dart';

SeasonalOverlay(
  type: SeasonalType.hearts,
  child: myScreen,
)
```

Choose snow for Christmas, confetti for New Year, hearts for Valentine's Day, bats for Halloween, eggs for Easter or discounts for Black Friday. Use a child with finite dimensions. Set `enabled: false` outside the event window. Your app controls dates and locale.

Run `flutter test` to check the package. See [the example](example/lib/main.dart) for switching effects.

MIT © 2026 Matheus Bristot. Include the [license](LICENSE) when redistributing.

## Interactive preview

Open the [main demo](docs/index.html) in a browser. Select a campaign, adjust the sliders and copy the generated Dart widget into a bounded Stack using Positioned.fill. The web preview is a visual reference. Flutter draws its own shapes.

| SeasonalType | Default count | Motion |
| --- | ---: | --- |
| snow | 80 | Wind and drifting flakes |
| hearts | 23 | Pulsing hearts |
| confetti | 65 | Spinning paper and fireworks |
| bats | 16 | Flying bats and sparks |
| eggs | 21 | Rotating patterned eggs |
| discounts | 26 | Tags and percentage signs |

The default fade starts at 35% of the available height and ends at 55%. Set fadeStart and fadeEnd between 0 and 1 in ascending order. Use positive values for speed, scale and particleCount.

For a second layout, try the [European banking demo](docs/europe.html).

## Run the Flutter example

From the repository root, run:

```sh
flutter pub get
flutter test
cd example
flutter pub get
flutter test
flutter run -d chrome
```

The example uses the local package. Change campaigns, speed, particle count, scale and fade bounds. Set `paused: true` to freeze the overlay, or `enabled: false` to remove the animation layer. The package uses only Dart and Flutter. The HTML previews are separate from the library.
