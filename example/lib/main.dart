import 'package:festive_fx/festive_fx.dart';
// Keep the example SDK-only and compatible with Flutter 3.22.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() =>
    runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: Demo()));

class Demo extends StatefulWidget {
  const Demo({super.key});
  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> {
  static const events = [
    ('Natal', 'Feliz Natal!', 0xff0c493a, Icons.park_rounded),
    ('Namorados', 'Amor em cada gesto', 0xff922249, Icons.favorite),
    ('Ano Novo', 'Feliz Ano Novo!', 0xff303579, Icons.auto_awesome),
    ('Halloween', 'Doces ou travessuras?', 0xff643991, Icons.nightlight_round),
    ('Páscoa', 'Feliz Páscoa!', 0xff755baa, Icons.egg_alt),
    ('Black Friday', 'Black Friday', 0xff191d23, Icons.sell),
  ];
  SeasonalType type = SeasonalType.snow;
  bool paused = false;
  double speed = 1, scale = 1;
  int count = SeasonalType.snow.count;
  RangeValues fade = const RangeValues(.35, .55);
  int generation = 0;

  void select(SeasonalType next) => setState(() {
        type = next;
        count = next.count;
        paused = false;
        speed = scale = 1;
        fade = const RangeValues(.35, .55);
        generation++;
      });

  Widget control(String label, double value, double min, double max,
          ValueChanged<double> change) =>
      Row(children: [
        SizedBox(width: 88, child: Text(label)),
        Expanded(
            child: Slider(
                value: value,
                min: min,
                max: max,
                onChanged: (v) => setState(() => change(v)))),
        Text(value.toStringAsFixed(max > 10 ? 0 : 2))
      ]);

  @override
  Widget build(BuildContext context) {
    final event = events[type.index];
    final color = Color(event.$3);
    return Scaffold(
        backgroundColor: const Color(0xffedf0f4),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 510),
                    child:
                        ListView(padding: const EdgeInsets.all(16), children: [
                      Row(children: [
                        const Expanded(
                            child: Text('Festive FX',
                                style: TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.bold))),
                        DropdownButton<SeasonalType>(
                            value: type,
                            items: [
                              for (final t in SeasonalType.values)
                                DropdownMenuItem(
                                    value: t, child: Text(events[t.index].$1))
                            ],
                            onChanged: (t) {
                              if (t != null) select(t);
                            })
                      ]),
                      const SizedBox(height: 12),
                      ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: SeasonalOverlay(
                              key: ValueKey(generation),
                              type: type,
                              particleCount: count,
                              speed: speed,
                              scale: scale,
                              paused: paused,
                              fadeStart: fade.start,
                              fadeEnd: fade.end,
                              child: Container(
                                  decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                        Color.lerp(color, Colors.black, .4)!,
                                        color
                                      ])),
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text('Bom dia, Matheus',
                                            style: TextStyle(
                                                color: Colors.white70)),
                                        SizedBox(
                                            height: 150,
                                            child: Row(children: [
                                              Expanded(
                                                  child: Text(event.$2,
                                                      style: const TextStyle(
                                                          fontSize: 30,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color:
                                                              Colors.white))),
                                              Icon(event.$4,
                                                  color:
                                                      const Color(0xffffdc92),
                                                  size: 68)
                                            ])),
                                        Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(18),
                                            decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(16)),
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                      'Saldo disponível'),
                                                  const Text(r'R$ 1.250,00',
                                                      style: TextStyle(
                                                          fontSize: 24,
                                                          fontWeight:
                                                              FontWeight.bold)),
                                                  const SizedBox(height: 14),
                                                  Wrap(spacing: 20, children: [
                                                    for (final item in [
                                                      (Icons.pix, 'Pix'),
                                                      (
                                                        Icons.receipt_long,
                                                        'Extrato'
                                                      ),
                                                      (
                                                        Icons.north_east,
                                                        'Transferir'
                                                      )
                                                    ])
                                                      Column(children: [
                                                        Icon(item.$1,
                                                            color: color),
                                                        Text(item.$2)
                                                      ])
                                                  ])
                                                ]))
                                      ])))),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                            child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                    backgroundColor: color),
                                onPressed: () =>
                                    setState(() => paused = !paused),
                                icon: Icon(
                                    paused ? Icons.play_arrow : Icons.pause),
                                label: Text(paused ? 'Continuar' : 'Pausar'))),
                        TextButton(
                            onPressed: () => select(type),
                            child: const Text('Reiniciar'))
                      ]),
                      control('Quantidade', count.toDouble(), 3, 180,
                          (v) => count = v.round()),
                      control('Velocidade', speed, .2, 3, (v) => speed = v),
                      control('Tamanho', scale, .3, 2.5, (v) => scale = v),
                      Text(
                          'Desaparecimento · ${(fade.start * 100).round()}% a ${(fade.end * 100).round()}%'),
                      RangeSlider(
                          values: fade,
                          divisions: 100,
                          onChanged: (v) {
                            if (v.end - v.start >= .01)
                              setState(() => fade = v);
                          }),
                    ])))));
  }
}
