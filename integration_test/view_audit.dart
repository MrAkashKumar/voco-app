import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:voco/app/theme.dart';
import 'package:voco/app/voco.dart';
import 'package:voco/app/home.dart';
import 'package:voco/practice/practice.dart';
import 'package:voco/settings/settings.dart';
import 'package:voco/growth/growth.dart';
import 'package:voco/data/store.dart';
import '../test/widget_store.dart';

/// Renders real routes with repeatable local learner histories on the test device.
class ViewAudit {
  ViewAudit(this.t);
  final WidgetTester t;
  VocoStore store = widgetStore();
  final _profile = ValueNotifier<int>(0);
  final _sizes = const [Size(320, 568), Size(393, 852), Size(844, 390)];
  final _frame = GlobalKey();
  final ids = <String>{};
  late GlobalKey<NavigatorState> _navigator;

  Future<void> open(
    Widget page, {
    bool dark = false,
    Size? size,
    double scale = 1,
    bool ios = false,
  }) async {
    _navigator = GlobalKey<NavigatorState>();
    final viewport = size ?? t.view.physicalSize / t.view.devicePixelRatio;
    final theme = dark ? vocoDarkTheme() : vocoTheme();
    await t.pumpWidget(
      ValueListenableBuilder<int>(
        valueListenable: _profile,
        builder: (context, index, _) {
          final dimensions = index == 0 ? viewport : _sizes[index - 1];
          final simulatedApple = index == 0 ? ios : index >= 2;
          final isApple = simulatedApple || (index == 0 && Platform.isIOS);
          return FittedBox(
            child: SizedBox.fromSize(
              size: dimensions,
              child: RepaintBoundary(
                key: _frame,
                child: StoreScope(
                  store: store,
                  child: MaterialApp(
                    navigatorKey: _navigator,
                    debugShowCheckedModeBanner: false,
                    theme: theme.copyWith(
                      platform: isApple
                          ? TargetPlatform.iOS
                          : TargetPlatform.android,
                    ),
                    builder: (context, child) {
                      final mq = MediaQuery.of(context);
                      final padding = index == 3
                          ? const EdgeInsets.fromLTRB(48, 0, 48, 21)
                          : simulatedApple
                          ? const EdgeInsets.only(top: 47, bottom: 34)
                          : index == 1
                          ? const EdgeInsets.only(top: 24, bottom: 16)
                          : mq.padding;
                      return MediaQuery(
                        data: mq.copyWith(
                          size: dimensions,
                          padding: padding,
                          viewPadding: padding,
                          textScaler: TextScaler.linear(
                            index == 1
                                ? 2
                                : index == 0
                                ? scale
                                : 1,
                          ),
                        ),
                        child: child!,
                      );
                    },
                    home: const Scaffold(),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    await t.pumpAndSettle();
    final screen = switch (page) {
      Today() => const VocoTabs(),
      PracticePage() => const VocoTabs(initialIndex: 1),
      GrowthPage() => const VocoTabs(initialIndex: 2),
      SettingsPage() => const VocoTabs(initialIndex: 3),
      _ => Scaffold(body: page),
    };
    _navigator.currentState!.push(
      PageRouteBuilder<void>(
        transitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => screen,
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> show(Finder finder) async {
    if (finder.evaluate().isEmpty &&
        find.byType(ListView).evaluate().isNotEmpty) {
      await t.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
        maxScrolls: 14,
      );
    }
    expect(finder, findsWidgets);
    if (finder.first.hitTestable().evaluate().isEmpty) {
      await t.ensureVisible(finder.first);
    }
    await t.pumpAndSettle();
  }

  Future<void> tap(String text) async {
    debugPrint('OPEN $text');
    final finder = find.text(text);
    await show(finder);
    await t.tap(finder.first);
    await t.pumpAndSettle();
  }

  Future<void> back() async {
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  }

  Future<void> shot(String id, String title, {String note = ''}) async {
    expect(ids.add(id), isTrue, reason: id);
    await t.pump(const Duration(milliseconds: 150));
    expect(t.takeException(), isNull, reason: id);
    final frame =
        _frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final picture = await frame.toImage(pixelRatio: 1);
    final data = await picture.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    final path = await getTemporaryDirectory();
    final dir = await Directory(
      '${path.path}/view-audit',
    ).create(recursive: true);
    await File(
      '${dir.path}/$id.png',
    ).writeAsBytes(data!.buffer.asUint8List(), flush: true);
    for (final index in [1, 2, 3, 0]) {
      _profile.value = index;
      await t.pump();
      await t.pump();
      expect(t.takeException(), isNull, reason: '$id profile $index');
    }
    await t.pumpAndSettle();
    final info = jsonEncode([id, title, note]);
    await File('${dir.path}/$id.json').writeAsString(info);
    debugPrint('VIEW $info');
  }
}
