import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Components → Shell`: the app shells of pages `05 — Product · Desktop`
/// and `06 — Product · Mobile` (package `shared`), one use case per Figma
/// variant, each in a stage with a container-width knob. Selection reacts
/// to taps. Sample texts are catalogue content, not app text.
abstract final class ShellFolder {
  static const String name = 'Shell';

  static const List<String> families = [
    'BottomNavigation',
    'MobileHeader',
    'Sidebar',
    'DesktopHeader',
    'DesktopFooter',
    'MobileFooter',
  ];

  /// Mobile stage widths: Figma 440, a common 390 and the narrowest 320.
  static const List<double> mobileWidths = [440, 390, 320];

  /// Desktop stage widths. The sidebar layout is a variant here: inside a
  /// stage the automatic window-width switch would not show both.
  static const List<double> desktopWidths = [1152, 720];

  /// Public web stage widths: Figma 1280 and the 1024 breakpoint of
  /// BRQ-12 S5.
  static const List<double> webWidths = [1280, 1024];

  static const List<String> mainLabels = [
    'Лента',
    'Мои встречи',
    'Уведомления',
    'Профиль',
  ];
  static const String createLabel = 'Создать';
  static const String signInLabel = 'Войти';
  static const List<String> languageNames = ['Русский', 'Қазақша', 'English'];

  /// Button labels of [languageNames] (Figma «RU» / «KZ» / «EN»).
  static const List<String> languageCodes = ['RU', 'KZ', 'EN'];
  static const String unreadLabel = '3 непрочитанных';
  static const String tagline = 'Less scrolling. More living.';
  static const String copyright = '© 2026 Kezin · Алматы';
  static const List<String> footerLinks = [
    'О проекте',
    'Правила сообщества',
    'Поддержка',
    'Пользовательское соглашение',
    'Политика конфиденциальности',
  ];
  static const String badgeLabel = 'Есть новое';
  static const String city = 'Алматы';
  static const String greeting = 'Добрый вечер, Баха';
  static const String searchLabel = 'Поиск';
  static const String brand = 'Kezin Admin';
  static const String sectionLabel = 'Разделы';
  static const String accountLabel = 'Модерация';
  static const String queueBadgeLabel = '3 новых';
  static const List<String> adminLabels = [
    'Очередь',
    'Пользователи',
    'Встречи',
    'Места',
    'Метрики',
    'Инциденты',
  ];
  static const List<KezinIcons> adminIcons = [
    KezinIcons.warning,
    KezinIcons.person,
    KezinIcons.plansOutline,
    KezinIcons.mapPin,
    KezinIcons.chart,
    KezinIcons.error,
  ];

  /// Figma `Active` of `Product/Mobile/BottomNavigation` (0-based).
  static const Map<String, int> bottomVariants = {
    'Feed': 0,
    'MyEvents': 1,
    'Notifications': 2,
    'Profile': 3,
  };

  /// Figma `Show Greeting` of `Product/Mobile/Header`.
  static const Map<String, bool> headerVariants = {
    'Logo': false,
    'Greeting': true,
  };

  /// Figma `Show Sign In` of `Product/Desktop/Header`: a guest (BRQ-12 S5)
  /// sees «Войти» instead of Profile.
  static const Map<String, bool> desktopHeaderVariants = {
    'Signed in': false,
    'Guest': true,
  };

  /// `Product/Desktop/Footer` and `Product/Mobile/Footer` have no variants.
  static const List<String> footerVariants = ['Default'];

  /// Figma `Layout` of `Product/Desktop/Sidebar` (collapsed).
  static const Map<String, bool> sidebarVariants = {
    'Expanded': false,
    'Compact': true,
  };

  static const KezinBadge _dot = KezinBadge.dot(
    size: KezinBadgeSize.small,
    tone: KezinBadgeTone.error,
    semanticLabel: badgeLabel,
  );

  /// Feed · My events · Notifications · Profile with the Figma icons.
  static List<KezinNavigationDestination> mainDestinations({
    required bool badges,
  }) => [
    KezinNavigationDestination(
      label: mainLabels[0],
      icon: KezinIcons.feedOutline,
      selectedIcon: KezinIcons.feedFilled,
    ),
    KezinNavigationDestination(
      label: mainLabels[1],
      icon: KezinIcons.plansOutline,
      selectedIcon: KezinIcons.plansFilled,
      badge: badges ? _dot : null,
    ),
    KezinNavigationDestination(
      label: mainLabels[2],
      icon: KezinIcons.bell,
      selectedIcon: KezinIcons.bell,
      badge: badges ? _dot : null,
    ),
    KezinNavigationDestination(
      label: mainLabels[3],
      icon: KezinIcons.profileOutline,
      selectedIcon: KezinIcons.profileFilled,
    ),
  ];

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _bottomNavigation(),
      _mobileHeader(),
      _sidebar(),
      _desktopHeader(),
      _desktopFooter(),
      _mobileFooter(),
    ],
  );

  static double _width(BuildContext context, List<double> widths) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Container width',
        options: widths,
        initialOption: widths.first,
        labelBuilder: (value) => value.toStringAsFixed(0),
      );

  static WidgetbookComponent _bottomNavigation() => WidgetbookComponent(
    name: 'BottomNavigation',
    useCases: [
      for (final MapEntry(key: variant, value: index) in bottomVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final create = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Create',
              initialValue: true,
            );
            final badges = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Badges',
              initialValue: true,
            );
            return ActionStage(
              width: _width(context, mobileWidths),
              child: SelectionValueHost<int>(
                key: ValueKey(variant),
                initialValue: index,
                builder: (context, value, onChanged) => KezinBottomNavigation(
                  destinations: mainDestinations(badges: badges),
                  selectedIndex: value,
                  onSelected: onChanged,
                  createLabel: create ? createLabel : null,
                  onCreate: create ? () {} : null,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _mobileHeader() => WidgetbookComponent(
    name: 'MobileHeader',
    useCases: [
      for (final MapEntry(key: variant, value: showGreeting)
          in headerVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final showLogo = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Logo',
              initialValue: true,
            );
            final cityText = context.knobs.string(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'City',
              initialValue: city,
            );
            final greetingText = context.knobs.string(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Greeting',
              initialValue: greeting,
            );
            final action = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Action',
            );
            return ActionStage(
              width: _width(context, mobileWidths),
              child: KezinMobileHeader(
                showLogo: showLogo,
                greeting: showGreeting ? greetingText : null,
                city: cityText.isEmpty ? null : cityText,
                onCityPressed: () {},
                actions: [
                  if (action)
                    KezinIconButton(
                      icon: KezinIcons.search,
                      type: KezinButtonType.text,
                      semanticLabel: searchLabel,
                      onPressed: () {},
                    ),
                ],
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _sidebar() => WidgetbookComponent(
    name: 'Sidebar',
    useCases: [
      for (final MapEntry(key: variant, value: compact)
          in sidebarVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: _width(context, desktopWidths),
            child: SizedBox(
              height: 720,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SelectionValueHost<bool>(
                    initialValue: compact,
                    builder: (context, collapsed, onCollapsedChanged) =>
                        SelectionValueHost<int>(
                          initialValue: 0,
                          builder: (context, value, onChanged) => KezinSidebar(
                            destinations: [
                              for (final (i, label) in adminLabels.indexed)
                                KezinNavigationDestination(
                                  label: label,
                                  icon: adminIcons[i],
                                  selectedIcon: adminIcons[i],
                                  badge: i == 0
                                      ? const KezinBadge.count(
                                          3,
                                          semanticLabel: queueBadgeLabel,
                                        )
                                      : null,
                                ),
                            ],
                            selectedIndex: value,
                            onSelected: onChanged,
                            brand: brand,
                            sectionLabel: sectionLabel,
                            collapsed: collapsed,
                            onCollapsedChanged: onCollapsedChanged,
                            footerBuilder: (context, compact) =>
                                KezinNavigationItem(
                                  label: accountLabel,
                                  icon: KezinIcons.settings,
                                  selectedIcon: KezinIcons.settings,
                                  selected: false,
                                  showLabel: !compact,
                                  onPressed: () {},
                                ),
                          ),
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _desktopHeader() => WidgetbookComponent(
    name: 'DesktopHeader',
    useCases: [
      for (final MapEntry(key: variant, value: guest)
          in desktopHeaderVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final create = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Create Action',
              initialValue: true,
            );
            final badge = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Badge',
              initialValue: !guest,
            );
            final all = mainDestinations(badges: false);
            return ActionStage(
              width: _width(context, webWidths),
              child: SelectionValueHost<int>(
                // Per variant: the guest has fewer destinations, so a
                // selection must not carry over from another use case.
                key: ValueKey(variant),
                initialValue: 0,
                builder: (context, value, onChanged) => SelectionValueHost<int>(
                  key: ValueKey('$variant language'),
                  initialValue: 0,
                  builder: (context, language, onLanguage) =>
                      KezinDesktopHeader(
                        destinations: [
                          all[0],
                          all[1],
                          KezinNavigationDestination(
                            label: all[2].label,
                            icon: all[2].icon,
                            selectedIcon: all[2].selectedIcon,
                            badge: badge
                                ? const KezinBadge.count(
                                    3,
                                    semanticLabel: unreadLabel,
                                  )
                                : null,
                          ),
                          if (!guest) all[3],
                        ],
                        selectedIndex: value,
                        onSelected: onChanged,
                        createLabel: create ? createLabel : null,
                        onCreate: create ? () {} : null,
                        languageLabel: languageCodes[language],
                        languages: [
                          for (final (i, name) in languageNames.indexed)
                            KezinMenuItem(
                              label: name,
                              selected: i == language,
                              onSelected: () => onLanguage(i),
                            ),
                        ],
                        signInLabel: guest ? signInLabel : null,
                        onSignIn: guest ? () {} : null,
                      ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static List<KezinFooterLink> _footerLinks() => [
    for (final label in footerLinks)
      KezinFooterLink(label: label, onPressed: () {}),
  ];

  static WidgetbookComponent _desktopFooter() => WidgetbookComponent(
    name: 'DesktopFooter',
    useCases: [
      for (final variant in footerVariants)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: _width(context, webWidths),
            child: KezinDesktopFooter(
              tagline: tagline,
              links: _footerLinks(),
              copyright: copyright,
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _mobileFooter() => WidgetbookComponent(
    name: 'MobileFooter',
    useCases: [
      for (final variant in footerVariants)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: _width(context, mobileWidths),
            child: KezinMobileFooter(
              tagline: tagline,
              links: _footerLinks(),
              copyright: copyright,
            ),
          ),
        ),
    ],
  );
}
