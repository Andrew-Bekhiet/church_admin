import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The colours a notebook widget is really drawn in, and the surface under
/// it, in the app's own theme: its cards are `primaryContainer`, the same
/// tan as `primary` in the light theme. Compare them with
/// `ContrastRatio.contrastAgainst`.
abstract final class NotebookContrast {
  /// WCAG 2.x: a control's parts and a bar's fill need 3:1.
  static const double forGraphics = 3;

  /// The app's theme, light or dark, without the great-feast colours.
  static ThemeData appTheme({required bool dark}) => ThemingService.getDefault(
    isDarkOverride: dark,
    greatFeastThemeOverride: false,
  );

  /// The colour of the surface [finder] is drawn on: its nearest [Material].
  static Color surfaceUnder(WidgetTester tester, Finder finder) =>
      tester
          .widget<Material>(
            find.ancestor(of: finder, matching: find.byType(Material)).first,
          )
          .color ??
      Theme.of(tester.element(finder)).canvasColor;

  /// The colour the text of [finder] (a [Text]) is drawn in.
  static Color textColorOf(WidgetTester tester, Finder finder) =>
      tester
          .renderObject<RenderParagraph>(
            find.descendant(
              of: finder,
              matching: find.byType(RichText),
              matchRoot: true,
            ),
          )
          .text
          .style
          ?.color ??
      ColorScheme.of(tester.element(finder)).onSurface;

  /// The label of the chip under [finder], and its fill over the page.
  static ({Color label, Color fill}) chipColorsOf(
    WidgetTester tester,
    Finder finder,
  ) {
    final label = find.descendant(
      of: finder,
      matching: find.byWidgetPredicate(
        (widget) => widget is RichText && widget.text.toPlainText().isNotEmpty,
      ),
    );
    final decoration = tester
        .widget<Ink>(find.descendant(of: finder, matching: find.byType(Ink)))
        .decoration;

    return (
      label: textColorOf(tester, label.last),
      fill: Color.alphaBlend(
        decoration is ShapeDecoration
            ? decoration.color ?? Colors.transparent
            : Colors.transparent,
        Theme.of(tester.element(finder)).scaffoldBackgroundColor,
      ),
    );
  }

  /// The fill and track [finder] (a [LinearProgressIndicator]) draws: its
  /// own colours, else the theme's, else Material 3's defaults.
  static ({Color fill, Color track}) barColorsOf(
    WidgetTester tester,
    Finder finder,
  ) {
    final bar = tester.widget<LinearProgressIndicator>(finder);
    final context = tester.element(finder);
    final barTheme = ProgressIndicatorTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return (
      fill: bar.color ?? barTheme.color ?? colorScheme.primary,
      track:
          bar.backgroundColor ??
          barTheme.linearTrackColor ??
          colorScheme.secondaryContainer,
    );
  }

  /// What tells the [Switch] under [finder] on from off: its track when
  /// on, its track's outline when off; its own colours, else the theme's,
  /// else Material 3's defaults.
  static ({Color onTrack, Color offOutline}) switchColorsOf(
    WidgetTester tester,
    Finder finder,
  ) {
    final switchFinder = find.descendant(
      of: finder,
      matching: find.byType(Switch),
    );
    final control = tester.widget<Switch>(switchFinder);
    final context = tester.element(switchFinder);
    final switchTheme = SwitchTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    const on = {WidgetState.selected};
    const off = <WidgetState>{};

    return (
      onTrack:
          control.activeTrackColor ??
          control.trackColor?.resolve(on) ??
          switchTheme.trackColor?.resolve(on) ??
          colorScheme.primary,
      offOutline:
          control.trackOutlineColor?.resolve(off) ??
          switchTheme.trackOutlineColor?.resolve(off) ??
          colorScheme.outline,
    );
  }
}
