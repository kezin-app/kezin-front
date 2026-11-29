import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/product_harness.dart';

const _name = 'Айдана К.';
const _meta = 'Алматы · в Kezin 1 год 2 месяца · Русский, Қазақша';

KezinProfileHeader _other({
  ImageProvider? cover,
  VoidCallback? onBack,
  VoidCallback? onMore,
  String? commercial = 'Коммерческий',
}) => KezinProfileHeader(
  name: _name,
  meta: _meta,
  commercialLabel: commercial,
  cover: cover,
  coverAlt: 'Горы',
  onBack: onBack ?? () {},
  onMore: onMore ?? () {},
);

KezinProfileHeader _own({
  ImageProvider? cover,
  KezinProfileUpload upload = KezinProfileUpload.none,
  double? progress,
  VoidCallback? onCoverTap,
  VoidCallback? onAvatarTap,
  VoidCallback? onEdit,
  VoidCallback? onSettings,
}) => KezinProfileHeader(
  view: KezinProfileView.own,
  name: _name,
  meta: _meta,
  cover: cover,
  upload: upload,
  uploadProgress: progress,
  coverActionLabel: cover == null ? 'Добавить обложку' : 'Изменить обложку',
  onCoverTap: onCoverTap ?? () {},
  onAvatarTap: onAvatarTap ?? () {},
  editLabel: 'Редактировать',
  onEdit: onEdit ?? () {},
  onSettings: onSettings ?? () {},
);

void main() {
  usePackageAssets();
  final theme = KezinTheme.light();
  final header = find.byType(KezinProfileHeader);

  // BRQ-02 R12: the cover is 3 : 1; the ring reaches a fifth of it.
  const coverHeight = 440 / 3;
  const overlap = coverHeight * 0.2;
  const block = coverHeight + 88 - overlap;

  testWidgets('layout: 3 : 1 cover, ring 88 reaching a fifth into it', (
    tester,
  ) async {
    await pumpProduct(tester, _other(), width: 440);
    final origin = tester.getTopLeft(header);
    expect(
      tester.getSize(find.byType(KezinCoverArt)),
      const Size(440, coverHeight),
    );
    final avatar = tester.getRect(find.byType(KezinAvatar));
    expect(avatar.size, const Size(80, 80));
    expect(
      avatar.topLeft - origin,
      offsetMoreOrLessEquals(const Offset(16 + 4, coverHeight - overlap + 4)),
    );
    expect(
      tester.widget<KezinAvatar>(find.byType(KezinAvatar)).size,
      KezinAvatarSize.extraLarge,
    );
    // Identity: 12 under the cover block, padding 16.
    expect(
      tester.getTopLeft(find.text(_name)) - origin,
      offsetMoreOrLessEquals(const Offset(16, block + 12)),
    );
    final name = tester.widget<Text>(find.text(_name));
    expect(name.style?.fontSize, theme.textTheme.headlineMedium?.fontSize);
    final meta = tester.widget<Text>(find.text(_meta));
    expect(meta.style?.color, theme.colorScheme.onSurfaceVariant);
    expect(find.byType(KezinStatusLabel), findsOneWidget);
  });

  testWidgets('other view: Back and More, no own actions', (tester) async {
    var back = 0;
    var more = 0;
    await pumpProduct(
      tester,
      _other(onBack: () => back++, onMore: () => more++),
      width: 440,
    );
    final buttons = tester
        .widgetList<KezinIconButton>(find.byType(KezinIconButton))
        .toList();
    expect(buttons.map((button) => button.icon), [
      KezinIcons.arrowBack,
      KezinIcons.moreVert,
    ]);
    expect(buttons.map((button) => button.type).toSet(), {
      KezinButtonType.text,
    });
    expect(buttons.first.semanticLabel, 'Назад');
    await tester.tap(find.byType(KezinIconButton).first);
    await tester.tap(find.byType(KezinIconButton).last);
    expect((back, more), (1, 1));
    expect(find.byType(KezinButton), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is KezinIcon && widget.icon == KezinIcons.camera,
      ),
      findsNothing,
    );
    // A photo cover makes the icon buttons Secondary.
    await pumpProduct(tester, _other(cover: testPhoto), width: 440);
    expect(
      tester
          .widgetList<KezinIconButton>(find.byType(KezinIconButton))
          .map((button) => button.type)
          .toSet(),
      {KezinButtonType.secondary},
    );
  });

  testWidgets('own view: cover action, settings, camera badge, edit', (
    tester,
  ) async {
    var cover = 0;
    var avatar = 0;
    var edit = 0;
    var settings = 0;
    await pumpProduct(
      tester,
      _own(
        onCoverTap: () => cover++,
        onAvatarTap: () => avatar++,
        onEdit: () => edit++,
        onSettings: () => settings++,
      ),
      width: 440,
    );
    final coverAction = tester.widget<KezinButton>(
      find.widgetWithText(KezinButton, 'Добавить обложку'),
    );
    expect(coverAction.type, KezinButtonType.secondary);
    expect(coverAction.size, KezinButtonSize.small);
    final editButton = tester.widget<KezinButton>(
      find.widgetWithText(KezinButton, 'Редактировать'),
    );
    expect(editButton.type, KezinButtonType.outlined);
    // Edit sits at the bottom end of the avatar row.
    expect(
      tester.getBottomRight(find.byWidget(editButton)),
      offsetMoreOrLessEquals(
        tester.getTopLeft(header) + const Offset(440 - 16, block),
      ),
    );
    final camera = find.byWidgetPredicate(
      (widget) => widget is KezinIcon && widget.icon == KezinIcons.camera,
    );
    expect(camera, findsOneWidget);
    await tester.tap(find.text('Добавить обложку'));
    await tester.tap(find.text('Редактировать'));
    await tester.tap(find.byType(KezinIconButton));
    await tester.tap(find.byType(KezinAvatar));
    await tester.tapAt(tester.getTopLeft(header) + const Offset(200, 90));
    expect((cover, avatar, edit, settings), (2, 1, 1, 1));
  });

  testWidgets('own view: the cover is pointer-only; one cover control', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _own(), width: 440);
    // The cover-action button is the only announced cover control.
    expect(find.bySemanticsLabel('Добавить обложку'), findsOneWidget);
    expect(find.bySemanticsLabel('Изменить обложку'), findsNothing);
    final avatar = tester.getSemantics(
      find.bySemanticsLabel(RegExp('АК|$_name')).first,
    );
    expect(avatar.hint, 'Изменить фото профиля');
    // The cover takes no keyboard focus.
    expect(
      find.descendant(
        of: find.byType(ExcludeFocus),
        matching: find.byType(KezinPressable),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ExcludeFocus>(
            find
                .ancestor(
                  of: find.byType(KezinCoverArt),
                  matching: find.byType(ExcludeFocus),
                )
                .first,
          )
          .excluding,
      isTrue,
    );
    handle.dispose();
  });

  testWidgets('a broken photo keeps the cover alt on the fallback art', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _other(cover: brokenPhoto), width: 440);
    expect(find.bySemanticsLabel('Горы'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('other view: the avatar opens the photo when asked to', (
    tester,
  ) async {
    var taps = 0;
    await pumpProduct(
      tester,
      KezinProfileHeader(
        name: _name,
        meta: _meta,
        onBack: () {},
        onAvatarTap: () => taps++,
      ),
      width: 440,
    );
    await tester.tap(find.byType(KezinAvatar));
    expect(taps, 1);
    // No camera badge: the photo is only viewed.
    expect(
      find.byWidgetPredicate(
        (widget) => widget is KezinIcon && widget.icon == KezinIcons.camera,
      ),
      findsNothing,
    );
  });

  testWidgets('other view: the avatar is inert without a callback', (
    tester,
  ) async {
    await pumpProduct(tester, _other(), width: 440);
    expect(
      find.ancestor(
        of: find.byType(KezinAvatar),
        matching: find.byType(KezinPressable),
      ),
      findsNothing,
    );
  });

  testWidgets('upload avatar: loading avatar, no badge', (tester) async {
    var avatarTaps = 0;
    await pumpProduct(
      tester,
      _own(
        upload: KezinProfileUpload.avatar,
        progress: 0.4,
        onAvatarTap: () => avatarTaps++,
      ),
      width: 440,
    );
    final avatar = tester.widget<KezinAvatar>(find.byType(KezinAvatar));
    expect(avatar.loading, isTrue);
    expect(avatar.progress, 0.4);
    // The avatar is inert while it uploads.
    await tester.tap(find.byType(KezinAvatar), warnIfMissed: false);
    expect(avatarTaps, 0);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is KezinIcon && widget.icon == KezinIcons.camera,
      ),
      findsNothing,
    );
  });

  testWidgets('upload cover: scrim, progress, cover action disabled', (
    tester,
  ) async {
    var coverTaps = 0;
    await pumpProduct(
      tester,
      _own(
        cover: testPhoto,
        upload: KezinProfileUpload.cover,
        progress: 0.6,
        onCoverTap: () => coverTaps++,
      ),
      width: 440,
    );
    // The cover is inert while it uploads.
    await tester.tapAt(tester.getTopLeft(header) + const Offset(200, 90));
    expect(coverTaps, 0);
    // The progress runs past the avatar ring.
    final bar = tester.getRect(find.byType(KezinProgress));
    final ring = tester.getRect(find.byType(KezinAvatar));
    expect(bar.left, greaterThan(ring.right + 4));
    expect(bar.right, tester.getRect(header).right - 16);
    expect(
      bar.bottom,
      moreOrLessEquals(tester.getTopLeft(header).dy + coverHeight - 8),
    );
    final progress = tester.widget<KezinProgress>(find.byType(KezinProgress));
    expect(progress.value, 0.6);
    expect(progress.semanticLabel, 'Загрузка фото');
    final scrimColor = theme.colorScheme.scrim.withValues(
      alpha: KezinState.overlayScrim,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == scrimColor,
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<KezinButton>(
            find.widgetWithText(KezinButton, 'Изменить обложку'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('a broken cover photo falls back to the mountain art', (
    tester,
  ) async {
    await pumpProduct(tester, _other(cover: brokenPhoto), width: 440);
    expect(tester.takeException(), isNull);
    expect(find.byType(KezinCoverArt), findsOneWidget);
  });

  testWidgets('other view ignores own-only parts; unbounded width 440', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      const KezinProfileHeader(
        name: _name,
        upload: KezinProfileUpload.avatar,
        editLabel: 'Редактировать',
      ),
      width: null,
    );
    expect(find.byType(KezinButton), findsNothing);
    expect(
      tester.widget<KezinAvatar>(find.byType(KezinAvatar)).loading,
      isFalse,
    );
    expect(tester.getSize(header).width, 440);
  });

  testWidgets('RTL: avatar at the start (right) edge, Edit at the end', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _own(),
      width: 440,
      direction: TextDirection.rtl,
    );
    final box = tester.getRect(header);
    expect(tester.getRect(find.byType(KezinAvatar)).right, box.right - 20);
    expect(
      tester.getRect(find.widgetWithText(KezinButton, 'Редактировать')).left,
      box.left + 16,
    );
  });

  testWidgets('an empty commercial label hides like null', (tester) async {
    await pumpProduct(tester, _other(commercial: ''), width: 440);
    expect(find.byType(KezinStatusLabel), findsNothing);
  });

  productGoldens(
    'profile_header',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        _other(),
        _own(),
        _own(cover: testPhoto, upload: KezinProfileUpload.cover, progress: 0.6),
      ],
    ),
    width: 440,
  );
}
