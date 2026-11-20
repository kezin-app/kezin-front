import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/components/actions/actions_folder.dart';
import 'package:kezin_widgetbook/src/components/containers/containers_folder.dart';
import 'package:kezin_widgetbook/src/components/data_display/data_display_folder.dart';
import 'package:kezin_widgetbook/src/components/desktop/desktop_folder.dart';
import 'package:kezin_widgetbook/src/components/feedback/feedback_folder.dart';
import 'package:kezin_widgetbook/src/components/inputs/inputs_folder.dart';
import 'package:kezin_widgetbook/src/components/navigation/navigation_folder.dart';
import 'package:kezin_widgetbook/src/components/overlays/overlays_folder.dart';
import 'package:kezin_widgetbook/src/components/product/product_folder.dart';
import 'package:kezin_widgetbook/src/components/scaffolds/scaffolds_folder.dart';
import 'package:kezin_widgetbook/src/components/search/search_folder.dart';
import 'package:kezin_widgetbook/src/components/selection/selection_folder.dart';
import 'package:kezin_widgetbook/src/components/shell/shell_folder.dart';
import 'package:kezin_widgetbook/src/foundations/elevation_page.dart';
import 'package:kezin_widgetbook/src/foundations/icons_page.dart';
import 'package:kezin_widgetbook/src/foundations/palette_page.dart';
import 'package:kezin_widgetbook/src/foundations/shape_page.dart';
import 'package:kezin_widgetbook/src/foundations/spacing_page.dart';
import 'package:kezin_widgetbook/src/foundations/type_scale_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// The Kezin design system catalogue.
///
/// The directory tree is written by hand: a component story adds one
/// [WidgetbookComponent] to [_directories].
class KezinWidgetbook extends StatelessWidget {
  const KezinWidgetbook({this.initialRoute = '/', super.key});

  /// Widgetbook route opened first, for example
  /// `/?path=foundations/palette/palette`.
  final String initialRoute;

  static const String foundationsFolder = 'Foundations';
  static const String componentsFolder = 'Components';
  static const String lightThemeName = 'Light';
  static const String darkThemeName = 'Dark';

  @override
  Widget build(BuildContext context) => Widgetbook(
    initialRoute: initialRoute,
    appBuilder: (context, child) => _CatalogueApp(child: child),
    addons: [
      // `MaterialThemeAddon` takes the `ThemeData` of `flutter/material.dart`,
      // a different type from the `material_ui` one `KezinTheme` returns.
      ThemeAddon<ThemeData>(
        themes: [
          WidgetbookTheme(name: lightThemeName, data: KezinTheme.light()),
          WidgetbookTheme(name: darkThemeName, data: KezinTheme.dark()),
        ],
        themeBuilder: (context, theme, child) =>
            _CatalogueTheme(data: theme, child: child),
      ),
    ],
    directories: _directories(),
  );

  static List<WidgetbookNode> _directories() => [
    WidgetbookFolder(
      name: foundationsFolder,
      children: [
        _page(PalettePage.name, const PalettePage()),
        _page(TypeScalePage.name, const TypeScalePage()),
        _page(SpacingPage.name, const SpacingPage()),
        _page(ShapePage.name, const ShapePage()),
        _page(ElevationPage.name, const ElevationPage()),
        _page(IconsPage.name, const IconsPage()),
      ],
    ),
    WidgetbookFolder(
      name: componentsFolder,
      children: [
        ActionsFolder.folder(),
        InputsFolder.folder(),
        SearchFolder.folder(),
        SelectionFolder.folder(),
        NavigationFolder.folder(),
        ScaffoldsFolder.folder(),
        DesktopFolder.folder(),
        DataDisplayFolder.folder(),
        ContainersFolder.folder(),
        FeedbackFolder.folder(),
        OverlaysFolder.folder(),
        ShellFolder.folder(),
        ProductFolder.folder(),
      ],
    ),
  ];

  /// A component with a single use case; Widgetbook lists it as one entry.
  static WidgetbookComponent _page(String name, Widget page) =>
      WidgetbookComponent(
        name: name,
        useCases: [WidgetbookUseCase.child(name: name, child: page)],
      );
}

/// The app around every use case. `material_ui`'s `MaterialApp`, because
/// Widgetbook's own app builders use `flutter/material.dart`.
class _CatalogueApp extends StatelessWidget {
  const _CatalogueApp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: KezinTheme.light(),
    localizationsDelegates: const [
      ...GlobalMaterialLocalizations.delegates,
      DesignSystemLocalizations.delegate,
      SharedLocalizations.delegate,
    ],
    // The locales of both catalogued packages.
    supportedLocales: {
      ...DesignSystemLocalizations.supportedLocales,
      ...SharedLocalizations.supportedLocales,
    }.toList(),
    home: child,
  );
}

/// Applies the theme selected in the theme addon to a use case.
class _CatalogueTheme extends StatelessWidget {
  const _CatalogueTheme({required this.data, required this.child});

  final ThemeData data;
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: data,
    child: _CatalogueSurface(child: child),
  );
}

/// Paints the surface of the selected theme behind a use case.
class _CatalogueSurface extends StatelessWidget {
  const _CatalogueSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Material(color: context.kezinColors.surface, child: child);
}
