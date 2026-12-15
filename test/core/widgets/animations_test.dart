import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:when_app/app/app_nav_bar.dart';
import 'package:when_app/core/utils/formatters.dart';
import 'package:when_app/core/widgets/animated_money.dart';
import 'package:when_app/core/widgets/pressable_scale.dart';
import 'package:when_app/core/widgets/staggered_entrance.dart';

Widget wrap(Widget child, {bool disableAnimations = false}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(body: child),
    ),
  );
}

FadeTransition _fadeOf(WidgetTester tester, Finder of) => tester.widget(
      find.ancestor(of: of, matching: find.byType(FadeTransition)).first,
    );

void main() {
  testWidgets('AnimatedMoney son değeri gösterir', (tester) async {
    await tester.pumpWidget(
      wrap(const AnimatedMoney(value: 1284.90, currency: 'TRY')),
    );
    await tester.pumpAndSettle();
    expect(find.text(formatMoney(1284.90, 'TRY')), findsOneWidget);
  });

  testWidgets('AnimatedMoney sıfırdan başlar', (tester) async {
    await tester.pumpWidget(
      wrap(const AnimatedMoney(value: 1284.90, currency: 'TRY')),
    );
    expect(find.text(formatMoney(0, 'TRY')), findsOneWidget);
  });

  testWidgets('AnimatedMoney değer değişince eskiden yeniye sayar',
      (tester) async {
    await tester.pumpWidget(
      wrap(const AnimatedMoney(value: 100, currency: 'TRY')),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      wrap(const AnimatedMoney(value: 200, currency: 'TRY')),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(formatMoney(100, 'TRY')), findsNothing);
    expect(find.text(formatMoney(200, 'TRY')), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text(formatMoney(200, 'TRY')), findsOneWidget);
  });

  testWidgets('animasyonlar kapalıyken AnimatedMoney ilk karede sonuç',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const AnimatedMoney(value: 50, currency: 'TRY'),
        disableAnimations: true,
      ),
    );
    expect(find.text(formatMoney(50, 'TRY')), findsOneWidget);
  });

  testWidgets('StaggeredEntrance play:false ilk karede tam görünür',
      (tester) async {
    await tester.pumpWidget(
      wrap(const StaggeredEntrance(index: 3, play: false, child: Text('x'))),
    );
    expect(
      find.descendant(
        of: find.byType(StaggeredEntrance),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
    expect(find.text('x'), findsOneWidget);
  });

  testWidgets('StaggeredEntrance play:true gecikmeyle belirir',
      (tester) async {
    await tester.pumpWidget(
      wrap(const StaggeredEntrance(index: 2, play: true, child: Text('x'))),
    );
    expect(_fadeOf(tester, find.text('x')).opacity.value, 0);
    await tester.pump(const Duration(milliseconds: 50));
    expect(_fadeOf(tester, find.text('x')).opacity.value, 0);
    await tester.pumpAndSettle();
    expect(_fadeOf(tester, find.text('x')).opacity.value, 1);
  });

  testWidgets('StaggeredEntrance animasyonlar kapalıyken doğrudan görünür',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const StaggeredEntrance(index: 2, play: true, child: Text('x')),
        disableAnimations: true,
      ),
    );
    expect(
      find.descendant(
        of: find.byType(StaggeredEntrance),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
  });

  testWidgets('StaggeredEntrance oynarken play false olursa yarıda kesilmez',
      (tester) async {
    await tester.pumpWidget(
      wrap(const StaggeredEntrance(index: 0, play: true, child: Text('x'))),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(
      wrap(const StaggeredEntrance(index: 0, play: false, child: Text('x'))),
    );
    final mid = _fadeOf(tester, find.text('x')).opacity.value;
    expect(mid, inExclusiveRange(0, 1));
  });

  testWidgets('PressableScale basılıyken küçülür', (tester) async {
    await tester.pumpWidget(
      wrap(const Center(child: PressableScale(child: ColoredBox(color: Colors.red, child: SizedBox(width: 100, height: 100))))),
    );
    double scale() => tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byType(PressableScale),
            matching: find.byType(ScaleTransition),
          ),
        )
        .scale
        .value;
    expect(scale(), 1);
    final gesture =
        await tester.startGesture(tester.getCenter(find.byType(PressableScale)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(scale(), closeTo(0.96, 0.001));
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(scale(), 1);
  });

  testWidgets('PressableScale onTap çağırır', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(Center(
        child: PressableScale(
          onTap: () => taps++,
          child: const ColoredBox(color: Colors.red, child: SizedBox(width: 100, height: 100)),
        ),
      )),
    );
    await tester.tap(find.byType(PressableScale));
    expect(taps, 1);
  });

  testWidgets('AppNavBar dört öğe gösterir, seçileni bildirir ve erişilebilir',
      (tester) async {
    final handle = tester.ensureSemantics();
    var index = 0;
    final tapped = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            bottomNavigationBar: AppNavBar(
              currentIndex: index,
              onTap: (i) => setState(() {
                tapped.add(i);
                index = i;
              }),
            ),
          ),
        ),
      ),
    );
    for (final l in ['Ana sayfa', 'Takvim', 'Özet', 'Ayarlar']) {
      expect(find.text(l), findsOneWidget);
    }
    expect(
      tester.getSemantics(find.bySemanticsLabel('Ana sayfa')),
      matchesSemantics(
        label: 'Ana sayfa',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    await tester.tap(find.text('Özet'));
    await tester.pumpAndSettle();
    expect(tapped, [2]);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Özet')),
      matchesSemantics(
        label: 'Özet',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('AppNavBar büyük yazı ölçeğinde taşmaz', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: Scaffold(
            bottomNavigationBar: AppNavBar(currentIndex: 0, onTap: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Ana sayfa'), findsOneWidget);
  });
}
