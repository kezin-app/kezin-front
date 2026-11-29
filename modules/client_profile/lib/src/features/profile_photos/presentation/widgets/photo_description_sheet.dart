import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/describe_photo_use_case.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';

/// The description Dialog of a photo (BRQ-02 S9 step 4, R12): one field of
/// up to 120 characters and "Save". Pops with the text, or null when closed.
abstract final class PhotoDescriptionSheet {
  static Future<String?> show(
    BuildContext context, {
    required String? current,
    required String title,
  }) => KezinBottomSheet.show<String>(
    context,
    useRootNavigator: true,
    builder: (sheetContext) =>
        _DescriptionContent(title: title, current: current),
  );
}

class _DescriptionContent extends StatefulWidget {
  const _DescriptionContent({required this.title, required this.current});

  final String title;
  final String? current;

  @override
  State<_DescriptionContent> createState() => _DescriptionContentState();
}

class _DescriptionContentState extends State<_DescriptionContent> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.current,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinBottomSheet<String>(
      title: widget.title,
      primaryAction: KezinOverlayAction<String>(
        label: l10n.photoDescriptionSave,
        // The text is read when the action runs, so the sheet closes there.
        closes: false,
        onPressed: () => Navigator.of(context).pop(_controller.text),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: KezinTextField(
          label: l10n.photoDescriptionLabel,
          controller: _controller,
          helperText: l10n.photoDescriptionHelper(
            DescribePhotoUseCase.maxLength,
          ),
          maxLength: DescribePhotoUseCase.maxLength,
          showCounter: true,
          autofocus: true,
          textInputAction: TextInputAction.done,
        ),
      ),
    );
  }
}
