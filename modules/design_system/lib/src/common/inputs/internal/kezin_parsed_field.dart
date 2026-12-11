import 'package:design_system/src/common/inputs/internal/kezin_editable_field.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// What [KezinParsedField.parse] made of the text: a value or the error
/// message to show.
typedef KezinParseResult<V> = ({V? value, String? error});

/// The editable Date, DateRange and Time fields (`Input Mode=Editable`):
/// typed text in the locale's format, read when the field loses focus or
/// on Enter.
///
/// An empty text clears the value; a text [parse] cannot read keeps the
/// text and shows its error (the caller's [errorText] wins); a read value
/// is reported once and shown again in the canonical [format]. The
/// chevron button calls [openPicker] with the control's context and the
/// current value (the typed text when it reads); a picked value replaces
/// the text, and a dismissed picker reads typed text not yet read.
/// Outside changes of [value] (and of the locale) update the text while
/// the field is not being edited.
///
/// A masked field sets [completeLength]: the text is read as soon as it
/// has that many characters, without waiting for the blur, and a text
/// that reads calls [onCompleted] (the owner moves the focus on). A masked
/// field selects its text when it gets the focus, so typing replaces it.
/// [trailingIcon] replaces the chevron of the picker button.
class KezinParsedField<V extends Object> extends StatefulWidget {
  const KezinParsedField({
    required this.label,
    required this.value,
    required this.format,
    required this.parse,
    required this.openPicker,
    required this.pickerLabel,
    this.leadingIcon,
    this.trailingIcon,
    this.completeLength,
    this.onCompleted,
    this.onChanged,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.successText,
    this.required = false,
    this.availability = KezinFieldAvailability.enabled,
    this.inputFormatters,
    this.keyboardType,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  final String label;
  final V? value;
  final String Function(BuildContext context, V value) format;
  final KezinParseResult<V> Function(BuildContext context, String text) parse;
  final Future<V?> Function(BuildContext anchor, V? current) openPicker;

  /// Accessible name of the chevron button.
  final String pickerLabel;
  final KezinIcons? leadingIcon;

  /// The icon of the picker button; null keeps the chevron.
  final KezinIcons? trailingIcon;

  /// The length of a complete masked text; null reads on blur and Enter
  /// only.
  final int? completeLength;

  /// A complete typed text was read into a value.
  final VoidCallback? onCompleted;
  final ValueChanged<V?>? onChanged;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final String? successText;
  final bool required;
  final KezinFieldAvailability availability;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<KezinParsedField<V>> createState() => _KezinParsedFieldState<V>();
}

class _KezinParsedFieldState<V extends Object>
    extends State<KezinParsedField<V>> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey _controlKey = GlobalKey();
  FocusNode? _ownFocusNode;

  /// The message of the last text that could not be read.
  String? _parseError;
  bool _edited = false;
  bool _picking = false;
  Locale? _locale;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The format needs the locale: the first text is written here, and
    // written again in a new locale unless the user is editing it.
    final locale = Localizations.maybeLocaleOf(context);
    if (locale != _locale) {
      final first = _locale == null;
      _locale = locale;
      if (first || (!_edited && _parseError == null)) _showValue();
    }
  }

  @override
  void didUpdateWidget(KezinParsedField<V> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocus);
      _focusNode.addListener(_onFocus);
    }
    if (oldWidget.value != widget.value && !_edited) {
      _parseError = null;
      _showValue();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    _ownFocusNode?.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _showValue() {
    final value = widget.value;
    _controller.text = value == null ? '' : widget.format(context, value);
  }

  void _onFocus() {
    if (_focusNode.hasFocus && widget.completeLength != null) {
      // A masked text is typed anew: the first digit replaces what is there
      // (an end prefilled after the start, for example).
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    }
    if (!_focusNode.hasFocus && _edited && !_picking) _read();
    if (mounted) setState(() {});
  }

  /// Reads the text; true when it made a value.
  bool _read() {
    _edited = false;
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _parseError = null);
      if (widget.value != null) widget.onChanged?.call(null);
      return false;
    }
    final result = widget.parse(context, text);
    final value = result.value;
    if (value == null) {
      setState(() => _parseError = result.error);
      return false;
    }
    final shown = widget.format(context, value);
    setState(() {
      _parseError = null;
      if (_controller.text != shown) _controller.text = shown;
    });
    if (value != widget.value) widget.onChanged?.call(value);
    return true;
  }

  void _onTextChanged(String text) {
    _edited = true;
    if (_parseError != null) setState(() => _parseError = null);
    if (text.length == widget.completeLength && _read()) {
      widget.onCompleted?.call();
    }
  }

  Future<void> _pick() async {
    final anchor = _controlKey.currentContext;
    if (anchor == null) return;
    var current = widget.value;
    if (_edited && _controller.text.trim().isNotEmpty) {
      current = widget.parse(context, _controller.text.trim()).value ?? current;
    }
    _picking = true;
    final V? result;
    try {
      result = await widget.openPicker(anchor, current);
    } finally {
      _picking = false;
    }
    final picked = result;
    if (!mounted) return;
    if (picked == null) {
      // Dismissed: the typed text is read as if the field had lost focus.
      if (_edited && !_focusNode.hasFocus) _read();
      return;
    }
    setState(() {
      _edited = false;
      _parseError = null;
      _controller.text = widget.format(context, picked);
    });
    if (picked != widget.value) widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) => KezinEditableField(
    label: widget.label,
    controller: _controller,
    focusNode: _focusNode,
    controlKey: _controlKey,
    availability: widget.availability,
    placeholder: widget.placeholder,
    helperText: widget.helperText,
    errorText: widget.errorText ?? _parseError,
    successText: widget.successText,
    required: widget.required,
    leadingIcon: widget.leadingIcon,
    trailingIcon: widget.trailingIcon,
    trailingLabel: widget.pickerLabel,
    onTrailingPressed: _pick,
    onChanged: _onTextChanged,
    onSubmitted: (_) {
      if (_edited) _read();
    },
    inputFormatters: widget.inputFormatters,
    keyboardType: widget.keyboardType,
    textInputAction: TextInputAction.done,
    autofocus: widget.autofocus,
  );
}
