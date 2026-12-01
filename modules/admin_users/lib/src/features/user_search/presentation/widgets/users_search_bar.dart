import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The search field of the users list with its Search button (BRQ-13 S3
/// step 1). A search is sent by Enter or the button, never while typing, and
/// not again for the text that is already searched or for an empty one.
///
/// Emptying the field by hand while a search is active resets the search,
/// and the clear button does the same, so the list is never left filtered
/// by a query that is no longer shown; a clear without an active search
/// sends one empty search.
class UsersSearchBar extends StatefulWidget {
  const UsersSearchBar({
    required this.onSearch,
    required this.activeSearch,
    this.initialValue,
    super.key,
  });

  /// Called with the text to search, or with `''` to reset the search.
  final ValueChanged<String> onSearch;

  /// The text now searched; null or empty when the list is not searched.
  final String? activeSearch;
  final String? initialValue;

  @override
  State<UsersSearchBar> createState() => _UsersSearchBarState();
}

class _UsersSearchBarState extends State<UsersSearchBar> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  bool get _hasActive => widget.activeSearch?.isNotEmpty ?? false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    final search = _controller.text.trim();
    return search.isNotEmpty && search != widget.activeSearch;
  }

  void _submit() {
    if (!_canSubmit) return;
    widget.onSearch(_controller.text.trim());
  }

  /// Text emptied by hand while a search is active resets the search. The
  /// clear button empties the text the same way, so this is its only reset
  /// while a search is active.
  void _onChanged(String value) {
    if (value.isEmpty && _hasActive) widget.onSearch('');
  }

  /// Clear without an active search: nothing was reset by [_onChanged].
  void _onCleared() {
    if (!_hasActive) widget.onSearch('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      spacing: KezinSpacing.spacing8,
      children: [
        Expanded(
          child: KezinSearchBar(
            placeholder: l10n.usersSearchHint,
            controller: _controller,
            focusNode: _focusNode,
            onSubmitted: (_) => _submit(),
            onChanged: _onChanged,
            onCleared: _onCleared,
          ),
        ),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, _) {
            final search = value.text.trim();
            final disabled = search.isEmpty || search == widget.activeSearch;
            return KezinButton(
              label: l10n.usersSearch,
              type: KezinButtonType.outlined,
              size: KezinButtonSize.small,
              leadingIcon: KezinIcons.search,
              expand: false,
              onPressed: disabled ? null : _submit,
            );
          },
        ),
      ],
    );
  }
}
