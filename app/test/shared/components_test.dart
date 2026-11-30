import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opream/shared/widgets/components/components.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 360, child: child))));

void main() {
  testWidgets('AppPrimaryButton taps, disables and loads', (t) async {
    var taps = 0;
    await t.pumpWidget(_wrap(AppPrimaryButton(label: 'Login', onPressed: () => taps++)));
    expect(t.getSize(find.byType(Material).last).height, 53);
    await t.tap(find.text('Login'));
    expect(taps, 1);

    await t.pumpWidget(_wrap(const AppPrimaryButton(label: 'Login', onPressed: null)));
    await t.tap(find.text('Login'));
    expect(taps, 1);

    await t.pumpWidget(_wrap(AppPrimaryButton(label: 'Login', onPressed: () => taps++, loading: true)));
    expect(find.text('Login'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await t.tap(find.byType(CircularProgressIndicator));
    expect(taps, 1);
  });

  testWidgets('AppOutlinedButton and AppTextButton', (t) async {
    var a = 0, b = 0;
    await t.pumpWidget(_wrap(Column(children: [
      AppOutlinedButton(label: 'Outlined', onPressed: () => a++, icon: const Icon(Icons.add)),
      AppTextButton(label: 'Text', onPressed: () => b++),
    ])));
    await t.tap(find.text('Outlined'));
    await t.tap(find.text('Text'));
    expect([a, b], [1, 1]);
  });

  testWidgets('UnderlineTextField shows error and reports input', (t) async {
    final c = TextEditingController();
    final f = FocusNode();
    String? last;
    await t.pumpWidget(_wrap(UnderlineTextField(
      controller: c,
      focusNode: f,
      iconAsset: 'assets/figma/mentor_home/search.svg',
      label: 'Email',
      error: 'Required',
      onChanged: (v) => last = v,
    )));
    expect(find.text('Required'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'a@b.c');
    expect(last, 'a@b.c');
    expect(f.hasFocus, isTrue);
  }, skip: false);

  testWidgets('AppSearchBar and SearchEntry', (t) async {
    final c = TextEditingController();
    var tapped = 0;
    String? q;
    await t.pumpWidget(_wrap(Column(children: [
      AppSearchBar(controller: c, iconAsset: 'assets/figma/mentor_home/search.svg', hintText: 'Search students', onChanged: (v) => q = v),
      SearchEntry(iconAsset: 'assets/figma/mentor_home/search.svg', hintText: 'Search jobs', onTap: () => tapped++),
    ])));
    await t.enterText(find.byType(TextField), 'abc');
    expect(q, 'abc');
    await t.tap(find.text('Search jobs'));
    expect(tapped, 1);
  });

  testWidgets('StatusPill, TagChip, IconBadge, LinearMeter render', (t) async {
    await t.pumpWidget(_wrap(const Column(children: [
      StatusPill(label: 'Pending', fillColor: Color(0x80F59E0B), borderColor: Colors.orange, textColor: Colors.orange),
      StatusPill(label: 'Inside', fillColor: Colors.blue, borderColor: Colors.blue, textColor: Colors.white, insideStroke: true),
      TagChip(label: 'Remote', style: TextStyle(fontSize: 10)),
      IconBadge(child: Icon(Icons.check)),
      IconBadge(radius: 8, child: Icon(Icons.check)),
      LinearMeter(value: 1.5),
    ])));
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Remote'), findsOneWidget);
    expect(t.getSize(find.byType(LinearMeter)).height, 8);
  });

  testWidgets('AppFilterChip toggles and shows count', (t) async {
    var taps = 0;
    await t.pumpWidget(_wrap(AppFilterChip(label: 'All', selected: true, count: 3, onTap: () => taps++)));
    expect(find.text('3'), findsOneWidget);
    await t.tap(find.text('All'));
    expect(taps, 1);
  });

  testWidgets('SectionHeader action fires', (t) async {
    var taps = 0;
    await t.pumpWidget(_wrap(SectionHeader(title: 'Opportunities', onAction: () => taps++)));
    await t.tap(find.text('See all'));
    expect(taps, 1);
    await t.pumpWidget(_wrap(const SectionHeader(title: 'Opportunities')));
    expect(find.text('See all'), findsNothing);
  });

  testWidgets('AppCard is tappable and BackHeader back works', (t) async {
    var card = 0, back = 0;
    await t.pumpWidget(_wrap(Column(children: [
      AppCard(onTap: () => card++, padding: const EdgeInsets.all(8), child: const Text('Body')),
      BackHeader(title: 'Title', onBack: () => back++),
    ])));
    await t.tap(find.text('Body'));
    await t.tap(find.byIcon(Icons.arrow_back));
    expect([card, back], [1, 1]);
    expect(find.text('Title'), findsOneWidget);
  });

  testWidgets('StepIndicator and InfoBanner render', (t) async {
    var taps = 0;
    await t.pumpWidget(_wrap(Column(children: [
      const StepIndicator(labels: ['A', 'B', 'C', 'D'], reached: 1),
      InfoBanner(message: 'Heads up', onTap: () => taps++),
      const InfoBanner(message: 'Body', title: 'Expired', icon: Icon(Icons.warning), radius: 20),
    ])));
    expect(find.text('4'), findsOneWidget);
    await t.tap(find.text('Heads up'));
    expect(taps, 1);
    expect(find.text('Expired'), findsOneWidget);
  });

  testWidgets('showAppSheet hosts a SheetScaffold', (t) async {
    await t.pumpWidget(MaterialApp(
      home: Builder(
        builder: (ctx) => Scaffold(
          body: TextButton(
            onPressed: () => showAppSheet<void>(
              ctx,
              builder: (_) => const SheetScaffold(title: 'Sheet title', children: [Text('Row')]),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.text('Sheet title'), findsOneWidget);
    expect(find.text('Row'), findsOneWidget);
  });
}
