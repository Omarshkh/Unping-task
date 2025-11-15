import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

// === Content from base_input.dart ===
class BaseInput extends StatefulWidget {
  /// Placeholder (hint) rendered when the field is empty.
  final String? placeholder;

  /// Validation message
  final String? validationMessage;

  /// identifies search input
  final bool isSearch;

  /// Tooltip message displayed below the input (can be helper or error).
  final String? tooltipMessage;

  /// Optional helper text displayed below the input when there's no error.
  final String? helperText;

  /// Error text displayed below the input; when provided, forces error state.
  final String? errorText;

  /// Text controller. If null, an internal controller is created.
  final TextEditingController? controller;

  /// Focus node. If null, an internal focus node is created.
  final FocusNode? focusNode;

  /// Called whenever the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the field (e.g., presses Enter).
  final ValueChanged<String>? onSubmitted;

  /// Whether the field is enabled.
  final bool enabled;

  /// Size of the input, impacting paddings, height, and typography.
  final InputSize size;

  /// Minimum number of lines (for multi-line / text area).
  final int? minLines;

  /// Maximum number of lines. When > 1, the field behaves as a textarea.
  final int? maxLines;

  /// Whether the text area is resizable via a bottom-right drag handle.
  final bool resizable;

  /// Maximum allowed characters (for counter). If null, counter is hidden
  /// unless [showCharacterCount] is true in which case we show current length.
  final int? maxLength;

  /// Whether to show a character count; when [maxLength] is null, show only
  /// current length.
  final bool showCharacterCount;

  /// Keyboard type.
  final TextInputType? keyboardType;

  /// Optional autofill hints.
  final Iterable<String>? autofillHints;

  /// Obscure (mask) the input — used for passwords.
  final bool obscureText;

  /// If true, shows an eye icon to toggle [obscureText].
  final bool showObscureToggle;

  /// If true, shows a visual strength indicator (passwords).
  final bool showStrengthIndicator;

  /// Custom strength calculator. If null, a default heuristic is used.
  final PasswordStrength Function(String value)? strengthCalculator;

  /// Show a clear (✕) button to reset the text (useful for search fields).
  final bool showClearButton;

  /// Force a specific state for showcasing (except when disabled).
  final InputState? forceState;

  /// Custom prefix widget (overrides [prefixIcon]).
  final Widget? prefix;

  /// Custom suffix widget (overrides [suffixIcon]).
  final Widget? suffix;

  /// Optional prefix icon (when [prefix] is null).
  final IconData? prefixIcon;

  /// Optional suffix icon (when [suffix] is null).
  final IconData? suffixIcon;

  /// Icon size for prefix/suffix.
  final double iconSize;

  /// Icon color for prefix/suffix.
  final Color? iconColor;

  /// Colors & visuals — derive from tokens by default but can be overridden.
  final Color? backgroundColor;
  final Color? hoverBackgroundColor;
  final Color? focusBackgroundColor;
  final Color? disabledBackgroundColor;

  final Color? borderColor;
  final Color? hoverBorderColor;
  final Color? focusBorderColor;
  final Color? disabledBorderColor;
  final double borderWidth;

  final double borderRadius;
  final Color? focusRingColor;
  final double focusRingWidth;

  /// Text and placeholder styles. If null, derived from [InputSize].
  final TextStyle? textStyle;
  final TextStyle? placeholderStyle;
  final TextStyle? labelStyle;
  final TextStyle? helperStyle;
  final TextStyle? errorStyle;

  /// Optional semantic label for accessibility.
  final String? semanticsLabel;

  /// Optional scroll physics override for multi-line content.
  final ScrollPhysics? scrollPhysics;

  /// Internal padding override. By default derived from [InputSize].
  final EdgeInsetsGeometry? contentPadding;

  /// Create a token-driven input field. Prefer using [Inputs] factories.
  const BaseInput({
    super.key,
    this.placeholder,
    this.tooltipMessage,
    this.helperText,
    this.errorText,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.size = InputSize.md,
    this.minLines,
    this.maxLines = 1,
    this.resizable = false,
    this.maxLength,
    this.showCharacterCount = false,
    this.prefix,
    this.suffix,
    this.prefixIcon,
    this.suffixIcon,
    this.iconSize = 0,
    this.iconColor,
    this.keyboardType,
    this.autofillHints,
    this.obscureText = false,
    this.showObscureToggle = false,
    this.showStrengthIndicator = false,
    this.strengthCalculator,
    this.showClearButton = false,
    this.forceState,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.focusBackgroundColor,
    this.disabledBackgroundColor,
    this.validationMessage,
    this.borderColor,
    this.hoverBorderColor,
    this.focusBorderColor,
    this.disabledBorderColor,
    this.isSearch = false,
    this.borderWidth = 1.0,
    this.borderRadius = 8.0,
    this.focusRingColor,
    this.focusRingWidth = 3.0,
    this.textStyle,
    this.placeholderStyle,
    this.labelStyle,
    this.helperStyle,
    this.errorStyle,
    this.semanticsLabel,
    this.scrollPhysics,
    this.contentPadding,
  });

  @override
  State<BaseInput> createState() => _BaseInputState();
}

class _BaseInputState extends State<BaseInput> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  var _ownsController = false;
  var _ownsFocusNode = false;
  var _focused = false;
  var _obscured = false;
  String? _validationMessage;
  double? _currentHeight;
  var _hasText = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode = widget.focusNode ?? FocusNode();
    _obscured = widget.obscureText;
    _focusNode.addListener(_onFocusChange);
    _controller.addListener(_onTextChanged);
    _validationMessage = widget.validationMessage;
  }

  @override
  void didUpdateWidget(covariant BaseInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
    if (!widget.resizable) {
      _currentHeight = null;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _controller.removeListener(_onTextChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() => _focused = _focusNode.hasFocus);
  }

  void _onTextChanged() {
    final text = _controller.text;
    final newHasText = text.isNotEmpty;

    if (newHasText != _hasText) {
      setState(() => _hasText = newHasText);
    }

    if (widget.onChanged != null) {
      widget.onChanged!(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spec = InputSizeTokens.of(context, widget.size);

// Base icon size proportional to text field height
    double resolvedIconSize = switch (widget.size) {
      InputSize.sm => 14.0,
      InputSize.md => 16.0,
      InputSize.lg => 18.0,
    };

// If user explicitly provided an iconSize, override
    if (widget.iconSize != 0) {
      resolvedIconSize = widget.iconSize;
    }

    final hasExplicitError =
        (widget.errorText?.isNotEmpty ?? false) || (_validationMessage != null);

    final InputState effectiveState = widget.forceState ??
        (hasExplicitError
            ? InputState.error
            : !widget.enabled
                ? InputState.disabled
                : _focused || _hasText
                    ? InputState.focused
                    : InputState.normal);

// Resolve error message
    final errorMessage = effectiveState == InputState.error
        ? (widget.errorText?.isNotEmpty == true
            ? widget.errorText
            : (_validationMessage?.isNotEmpty == true
                ? _validationMessage
                : 'Error message'))
        : null;

// Tooltip should show error message if error, else normal tooltip
    final tooltip = errorMessage ?? widget.tooltipMessage;

    final baseTextStyle = widget.textStyle ?? TextStyle(fontSize: 14, fontWeight: FontWeight.w400);
    final textStyle = baseTextStyle
        .merge(spec.textStyle)
        .copyWith(color: const Color(0xFFF2F4F7));
    final placeholderStyle = widget.placeholderStyle ??
        textStyle.copyWith(
          color: effectiveState == InputState.disabled
              ? const Color(0xFFD0D5DD).withValues(alpha: 0.25)
              : const Color(0xFF98A2B3),
        );
    final helperStyle = widget.helperStyle ??
        TextStyle(fontSize: 12, fontWeight: FontWeight.w400).copyWith(
          color: effectiveState == InputState.error
              ? const Color(0xFFD92D20)
              : const Color(0xFF98A2B3),
        );
    final isDisabled = effectiveState == InputState.disabled;
    final strut = StrutStyle.fromTextStyle(textStyle, forceStrutHeight: true);

    final editable = EditableText(
      controller: _controller,
      focusNode: _focusNode,
      style: textStyle,
      strutStyle: strut,
      textAlign: TextAlign.start,
      textDirection: TextDirection.ltr,
      keyboardType: widget.keyboardType ??
          (widget.maxLines != null && widget.maxLines! > 1
              ? TextInputType.multiline
              : TextInputType.text),
      obscureText: _obscured,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      onChanged: (v) {
        if (widget.onChanged != null) {
          widget.onChanged!(v);
        }
      },
      onSubmitted: widget.onSubmitted,
      autofocus: false,
      selectionColor: const Color(0xFFD0D5DD),
      readOnly: isDisabled,
      enableInteractiveSelection: !isDisabled,
      cursorColor: const Color(0xFFFFFFFF),
      backgroundCursorColor: const Color(0xFFFFFFFF),
      autocorrect: true,
      enableSuggestions: true,
      expands: false,
      forceLine: true,
    );

    final isTextArea = (widget.maxLines ?? 1) > 1;
    final isSingleLine = !isTextArea;

    final resolvedPadding = widget.contentPadding ?? spec.padding;
    final contentHeight =
        (spec.minHeight - resolvedPadding.vertical).clamp(16.0, spec.minHeight);

    // Prefix & Suffix
    final List<Widget> rowChildren = [];
    if (widget.prefix != null) {
      rowChildren.add(Padding(
        padding: const EdgeInsets.only(right: 8.0),
        child: widget.prefix!,
      ));
    }

    final List<Widget> suffixUtilities = [];

    if (widget.suffix != null) {
      suffixUtilities.add(widget.suffix!);
    }

    if (suffixUtilities.isNotEmpty) {
      rowChildren.add(const SizedBox(width: 8.0));
      rowChildren.addAll(suffixUtilities
          .map((w) => Padding(padding: const EdgeInsets.only(left: 4.0), child: w)));
    }

    Widget inputStack = Stack(
      children: [
        if (_controller.text.isEmpty &&
            (widget.placeholder?.isNotEmpty ?? false))
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 2.0),
            child: IgnorePointer(
              child: Align(
                alignment:
                    isTextArea ? Alignment.topLeft : Alignment.centerLeft,
                child: Text(
                  widget.placeholder ?? '',
                  style: placeholderStyle,
                  strutStyle: strut,
                ),
              ),
            ),
          ),
        Align(
          alignment: isTextArea ? Alignment.topLeft : Alignment.centerLeft,
          child: editable,
        ),
      ],
    );

    Widget maybeResizable(Widget child) {
      if (!widget.resizable || !isTextArea) return child;
      _currentHeight ??= math.max(spec.minHeight,
          (widget.minLines ?? 3) * (spec.textStyle.fontSize ?? 16) * 1.4);
      return ResizableBox(
        initialHeight: _currentHeight!,
        onHeightChanged: (h) => setState(() => _currentHeight = h),
        child: ConstrainedBox(
          constraints:
              BoxConstraints(minHeight: spec.minHeight, maxHeight: 600),
          child: SizedBox(height: _currentHeight, child: child),
        ),
      );
    }

    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeInOut,
      constraints: BoxConstraints(minHeight: spec.minHeight),
      padding: resolvedPadding,
      decoration: BoxDecoration(
        color: const Color(0xFF475467),
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: effectiveState == InputState.error
              ? const Color(0xFFD92D20)
              : effectiveState == InputState.focused
                  ? const Color(0xFF667085)
                  : effectiveState == InputState.disabled
                      ? Color(0x00000000)
                      : const Color(0xFF667085),
          width: widget.borderWidth,
        ),
        boxShadow: effectiveState == InputState.focused
            ? [
                BoxShadow(
                  color: const Color(0xFF667085),
                  blurRadius: 0,
                  spreadRadius: widget.focusRingWidth,
                ),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment:
            isTextArea ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          if (widget.isSearch) ...[
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: isSingleLine
                  ? ConstrainedBox(
                      constraints: BoxConstraints.tightFor(
                        height: contentHeight,
                        width: contentHeight,
                      ),
                      child: Center(
                        child: CustomPaint(
                          size: Size.square(resolvedIconSize),
                          painter: SearchIconPainter(
                            color: widget.iconColor ?? const Color(0xFF98A2B3),
                          ),
                        ),
                      ),
                    )
                  : CustomPaint(
                      size: Size.square(resolvedIconSize),
                      painter: SearchIconPainter(
                        color: widget.iconColor ?? const Color(0xFF98A2B3),
                      ),
                    ),
            ),
          ] else if (widget.prefix != null || widget.prefixIcon != null) ...[
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: widget.prefix ??
                  Icon(
                    widget.prefixIcon,
                    size: resolvedIconSize,
                    color: widget.iconColor ?? const Color(0xFF98A2B3),
                  ),
            ),
          ],
          Expanded(child: inputStack),
          if ((widget.showClearButton || widget.isSearch) &&
              _controller.text.isNotEmpty &&
              widget.enabled) ...[
            isSingleLine
                ? ConstrainedBox(
                    constraints: BoxConstraints.tightFor(
                      height: contentHeight,
                      width: contentHeight,
                    ),
                    child: Semantics(
                      label: 'Clear text',
                      button: true,
                      // coverage:ignore-start
                      onTap: () {
                        _controller.clear();
                        _focusNode.requestFocus();
                      },
                      // coverage:ignore-end
                      child: _IconButton(
                        icon: CustomPaint(
                          size: Size(resolvedIconSize, resolvedIconSize),
                          painter: XIconPainter(
                            color: widget.iconColor ?? const Color(0xFF98A2B3),
                          ),
                        ),
                        onTap: () {
                          _controller.clear();
                          _focusNode.requestFocus();
                        },
                      ),
                    ),
                  )
                : Semantics(
                    label: 'Clear text',
                    button: true,
                    // coverage:ignore-start

                    onTap: () {
                      _controller.clear();
                      _focusNode.requestFocus();
                    },
                    // coverage:ignore-end
                    child: _IconButton(
                      icon: CustomPaint(
                        size: Size(resolvedIconSize, resolvedIconSize),
                        painter: XIconPainter(
                          color: widget.iconColor ?? const Color(0xFF98A2B3),
                        ),
                      ),
                      onTap: () {
                        _controller.clear();
                        _focusNode.requestFocus();
                      },
                    ),
                  ),
          ],
          if (widget.showObscureToggle &&
              _controller.text.isNotEmpty &&
              widget.enabled) ...[
            isSingleLine
                ? ConstrainedBox(
                    constraints: BoxConstraints.tightFor(
                      height: contentHeight,
                      width: contentHeight,
                    ),
                    child: Semantics(
                      label: _obscured ? 'Show password' : 'Hide password',
                      button: true,
                      // coverage:ignore-start

                      onTap: () => setState(() => _obscured = !_obscured),
                      child: _IconButton(
                        icon: CustomPaint(
                          size: Size.square(resolvedIconSize),
                          painter: _obscured
                              ? VisibilityOffIconPainter(
                                  color:
                                      widget.iconColor ?? const Color(0xFF98A2B3),
                                )
                              : VisibilityIconPainter(
                                  color:
                                      widget.iconColor ?? const Color(0xFF98A2B3),
                                ),
                        ),
                        onTap: () => setState(() => _obscured = !_obscured),
                      ),
                      // coverage:ignore-end
                    ),
                  )
                // coverage:ignore-start
                : Semantics(
                    label: _obscured ? 'Show password' : 'Hide password',
                    button: true,

                    onTap: () => setState(() => _obscured = !_obscured),
                    child: _IconButton(
                      icon: CustomPaint(
                        size: Size.square(resolvedIconSize),
                        painter: _obscured
                            ? VisibilityOffIconPainter(
                                color: widget.iconColor ?? const Color(0xFF98A2B3),
                              )
                            : VisibilityIconPainter(
                                color: widget.iconColor ?? const Color(0xFF98A2B3),
                              ),
                      ),
                      onTap: () => setState(() => _obscured = !_obscured),
                    ),
                    // coverage:ignore-end
                  ),
          ],
          if (!widget.isSearch &&
              (widget.suffix != null || widget.suffixIcon != null)) ...[
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: isSingleLine
                  ? ConstrainedBox(
                      constraints: BoxConstraints.tightFor(
                        height: contentHeight,
                        width: contentHeight,
                      ),
                      child: Center(
                        child: widget.suffix ??
                            Icon(
                              widget.suffixIcon,
                              size: resolvedIconSize,
                              color: widget.iconColor ?? const Color(0xFF98A2B3),
                            ),
                      ),
                    )
                  : (widget.suffix ??
                      Icon(
                        widget.suffixIcon,
                        size: resolvedIconSize,
                        color: widget.iconColor ?? const Color(0xFF98A2B3),
                      )),
            ),
          ],
          if (widget.showCharacterCount || widget.maxLength != null)
            Text(
              widget.maxLength != null
                  ? '${_controller.text.characters.length}/${widget.maxLength}'
                  : '${_controller.text.characters.length}',
              style: helperStyle.copyWith(
                color: const Color(0xFF98A2B3),
              ),
            )
        ],
      ),
    );

    final fieldColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.autofillHints != null)
          AutofillGroup(child: maybeResizable(box))
        else
          maybeResizable(box),
        if (tooltip != null ||
            widget.maxLength != null ||
            widget.showCharacterCount) ...[
          Row(
            children: [
              if (tooltip != null)
                Expanded(
                  child: Semantics(
                    hint: tooltip,
                    child: Text(
                      tooltip,
                      style: helperStyle,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ),
              if (tooltip != null) const SizedBox(width: 8),
            ],
          ),
        ],
        _buildStrengthIndicator(),
      ],
    );

    return Semantics(
      label: widget.semanticsLabel ?? widget.placeholder,
      textField: true,
      enabled: widget.enabled,
      value: _controller.text,
      hint: widget.placeholder,
      child: fieldColumn,
    );
  }

  PasswordStrength _calculateStrength(String value) {
    if (widget.strengthCalculator != null) {
      return widget.strengthCalculator!(value);
    }
    // Default heuristic
    if (value.length > 7 &&
        RegExp(r'[A-Z]').hasMatch(value) &&
        RegExp(r'[0-9]').hasMatch(value)) {
      return PasswordStrength.strong;
    } else if (value.length >= 6) {
      return PasswordStrength.medium;
    } else {
      return PasswordStrength.weak;
    }
  }

  Widget _buildStrengthIndicator() {
    if (!widget.showStrengthIndicator || _controller.text.isEmpty) {
      return const SizedBox.shrink();
    }

    final strength = _calculateStrength(_controller.text);
    final colors = PasswordStrengthColors(
      weak: const Color(0xFFF04438),
      medium: const Color(0xFFEAB308),
      strong: const Color(0xFF34D399),
    );

    Color color;
    String label;
    switch (strength) {
      case PasswordStrength.weak:
        color = colors.weak;
        label = 'Weak';
        break;
      case PasswordStrength.medium:
        color = colors.medium;
        label = 'Medium';
        break;
      case PasswordStrength.strong:
        color = colors.strong;
        label = 'Strong';
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4.0),
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400).copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Lightweight icon button used inside the field for suffix/prefix controls.
class _IconButton extends StatelessWidget {
  final Widget icon;
  final VoidCallback? onTap;

  const _IconButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 32.0,
        height: 32.0,
        child: Center(
          child: icon,
        ),
      ),
    );
  }
}

/// A resizable wrapper that adds a bottom-right drag handle.
class ResizableBox extends StatefulWidget {
  final double initialHeight;
  final Widget child;
  final ValueChanged<double> onHeightChanged;

  const ResizableBox({
    super.key,
    required this.initialHeight,
    required this.child,
    required this.onHeightChanged,
  });

  @override
  State<ResizableBox> createState() => _ResizableBoxState();
}

class _ResizableBoxState extends State<ResizableBox> {
  late double _height;

  @override
  void initState() {
    super.initState();
    _height = widget.initialHeight;
  }

  @override
  void didUpdateWidget(covariant ResizableBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialHeight != widget.initialHeight) {
      _height = widget.initialHeight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(height: _height, child: widget.child),
        Positioned(
          right: 4.0,
          bottom: 4.0,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanUpdate: (details) {
              setState(() {
                _height = (_height + details.delta.dy)
                    .clamp(80.0, 600.0);
                widget.onHeightChanged(_height);
              });
            },
            child: const SizedBox(
              width: 16.0,
              height: 16.0,
              child: CustomPaint(
                painter: ResizeHandlePainter(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ResizeHandlePainter extends CustomPainter {
  const ResizeHandlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF98A2B3)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(size.width * 0.20, size.height * 0.80),
        Offset(size.width * 0.80, size.height * 0.20), paint);
    canvas.drawLine(Offset(size.width * 0.35, size.height * 0.95),
        Offset(size.width * 0.95, size.height * 0.35), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class XIconPainter extends CustomPainter {
  final Color color;

  XIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Draw X shape
    canvas.drawLine(
      Offset(size.width * 0.25, size.height * 0.25),
      Offset(size.width * 0.75, size.height * 0.75),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.75, size.height * 0.25),
      Offset(size.width * 0.25, size.height * 0.75),
      paint,
    );
  }

  // coverage:ignore-start
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// coverage:ignore-end
}

class SearchIconPainter extends CustomPainter {
  final Color color;

  SearchIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw circle (lens)
    final radius = size.width * 0.35;
    final center = Offset(size.width * 0.45, size.height * 0.45);
    canvas.drawCircle(center, radius, paint);

    // Draw handle
    final startHandle = Offset(
      center.dx + radius * 0.7,
      center.dy + radius * 0.7,
    );
    final endHandle = Offset(size.width * 0.85, size.height * 0.85);

    canvas.drawLine(startHandle, endHandle, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class VisibilityIconPainter extends CustomPainter {
  final Color color;

  VisibilityIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.25;

    // Eye outline (oval)
    final eyeRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.7,
      height: size.height * 0.5,
    );
    canvas.drawOval(eyeRect, paint);

    // Iris (circle in the middle)
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class VisibilityOffIconPainter extends CustomPainter {
  final Color color;

  VisibilityOffIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.25;

    // Eye outline (oval)
    final eyeRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.7,
      height: size.height * 0.5,
    );
    canvas.drawOval(eyeRect, paint);

    // Iris
    canvas.drawCircle(center, radius, paint);

    // Slash line
    canvas.drawLine(
      Offset(size.width * 0.2, size.height * 0.2),
      Offset(size.width * 0.8, size.height * 0.8),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


// === Content from input_types.dart ===
enum InputSize {
  /// Small Input - compact size
  sm,

  /// Medium Input - default size
  md,

  /// Large Input - expanded size
  lg,
}

/// Input visual states (can be forced for showcasing)
enum InputState {
  /// Normal state - default appearance
  normal,

  /// Focused state - when input interaction began
  focused,

  /// Disabled state - when input is not interactive
  disabled,

  /// Error state - when input has error message
  error,
}

/// Password strength buckets
enum PasswordStrength {
  /// Weak password - weak password message
  weak,

  /// Medium password - medium password message
  medium,

  /// Strong password - strong password message
  strong,
}

/// Signature for validating input values.
/// Return a **string** to show an error message, or **null** when valid.

/// Compact spec describing paddings and text style derived from [InputSize].
class InputSizeSpec {
  final EdgeInsets padding; // content padding inside the field
  final TextStyle textStyle; // text style for input value
  final double minHeight; // suggested min height for single-line fields

  const InputSizeSpec({
    required this.padding,
    required this.textStyle,
    required this.minHeight,
  });
}

/// Maps [InputSize] to concrete paddings, min heights and typography.
/// Uses design tokens from UiTextStyles where possible, with sensible fallbacks.
class InputSizeTokens {
  static InputSizeSpec of(BuildContext context, InputSize size) {
    switch (size) {
      case InputSize.sm:
        return InputSizeSpec(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle:
              TextStyle(fontSize: 12, fontWeight: FontWeight.w400).copyWith(fontWeight: FontWeight.w500),
          minHeight: 36,
        );
      case InputSize.md:
        return InputSizeSpec(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          textStyle:
              TextStyle(fontSize: 14, fontWeight: FontWeight.w400).copyWith(fontWeight: FontWeight.w500),
          minHeight: 40,
        );
      case InputSize.lg:
        return InputSizeSpec(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle:
              TextStyle(fontSize: 16, fontWeight: FontWeight.w400).copyWith(fontWeight: FontWeight.w500),
          minHeight: 48,
        );
    }
  }
}

/// Configuration for password strength calculation.
class PasswordStrengthColors {
  final Color weak;
  final Color medium;
  final Color strong;

  const PasswordStrengthColors({
    required this.weak,
    required this.medium,
    required this.strong,
  });
}


// === Content from input_variants.dart ===
class Inputs {
  /// Standard single-line text input.
  static BaseInput text({
    String? label,
    String? placeholder,
    IconData? prefixIcon,
    IconData? suffixIcon,
    String? tooltipMessage,
    String? helperText,
    String? errorText,
    TextEditingController? controller,
    FocusNode? focusNode,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    bool enabled = true,
    bool readOnly = false,
    InputSize size = InputSize.md,
    Color? iconColor,
    double? iconSize,
    Widget? prefix,
    Widget? suffix,
    Iterable<String>? autofillHints,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    InputState? forceState,
  }) {
    return BaseInput(
      placeholder: placeholder,
      tooltipMessage: tooltipMessage,
      helperText: helperText,
      iconColor: iconColor,
      iconSize: iconSize ?? 18,
      errorText: errorText,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      enabled: enabled,
      size: size,
      prefix: prefix,
      suffix: suffix,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      autofillHints: autofillHints,
      keyboardType: keyboardType ?? TextInputType.text,
      forceState: forceState,
      backgroundColor: const Color(0xFFFFFFFF),
      focusBackgroundColor: const Color(0xFF1D2939),
      borderColor: const Color(0xFFFFFFFF),
      focusBorderColor: const Color(0xFFFFFFFF),
      focusRingColor: const Color(0xFF98A2B3),
      borderWidth: 1.0,
      borderRadius: 8.0,
      maxLines: 1,
      minLines: 1,
    );
  }

  /// Multi-line text area input.
  static BaseInput textArea({
    String? label,
    String? placeholder,
    String? tooltipMessage,
    String? helperText,
    String? errorText,
    TextEditingController? controller,
    FocusNode? focusNode,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    bool enabled = true,
    bool readOnly = false,
    InputSize size = InputSize.md,
    int minLines = 3,
    int? maxLines,
    bool resizable = true,
    int? maxLength,
    bool showCharacterCount = true,
    Iterable<String>? autofillHints,
    InputState? forceState,
  }) {
    return BaseInput(
      placeholder: placeholder,
      tooltipMessage: tooltipMessage,
      helperText: helperText,
      errorText: errorText,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      enabled: enabled,
      size: size,
      minLines: minLines,
      maxLines: maxLines ?? 8,
      resizable: resizable,
      maxLength: maxLength,
      showCharacterCount: showCharacterCount,
      autofillHints: autofillHints,
      keyboardType: TextInputType.multiline,
      forceState: forceState,
      backgroundColor: const Color(0xFFFFFFFF),
      focusBackgroundColor: const Color(0xFF1D2939),
      borderColor: const Color(0xFFFFFFFF),
      focusBorderColor: const Color(0xFFFFFFFF),
      focusRingColor: const Color(0xFF98A2B3),
      borderWidth: 1.0,
      borderRadius: 8.0,
    );
  }

  /// Search-optimized input with a leading search icon and a clear button.
  static BaseInput search({
    String? placeholder = 'Search',
    String? tooltipMessage,
    TextEditingController? controller,
    FocusNode? focusNode,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    bool enabled = true,
    InputSize size = InputSize.md,
    InputState? forceState,
  }) {
    return BaseInput(
      placeholder: placeholder,
      tooltipMessage: tooltipMessage,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      enabled: enabled,
      size: size,
      showClearButton: true,
      isSearch: true,
      keyboardType: TextInputType.text,
      forceState: forceState,
      semanticsLabel: 'Search',
      backgroundColor: const Color(0xFFFFFFFF),
      focusBackgroundColor: const Color(0xFF1D2939),
      borderColor: const Color(0xFFFFFFFF),
      focusBorderColor: const Color(0xFFFFFFFF),
      focusRingColor: const Color(0xFF98A2B3),
      borderWidth: 1.0,
      borderRadius: 8.0,
      maxLines: 1,
      minLines: 1,
    );
  }

  /// Password input with show/hide toggle and optional strength indicator.
  static BaseInput password({
    String? label,
    String? placeholder,
    String? tooltipMessage,
    String? helperText,
    String? errorText,
    TextEditingController? controller,
    FocusNode? focusNode,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    bool enabled = true,
    bool readOnly = false,
    InputSize size = InputSize.md,
    bool showStrengthIndicator = true,
    PasswordStrength Function(String value)? strengthCalculator,
    Iterable<String>? autofillHints = const [AutofillHints.password],
    InputState? forceState,
  }) {
    return BaseInput(
      placeholder: placeholder,
      tooltipMessage: tooltipMessage,
      helperText: helperText,
      errorText: errorText,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      enabled: enabled,
      size: size,
      obscureText: true,
      showObscureToggle: true,
      showStrengthIndicator: showStrengthIndicator,
      strengthCalculator: strengthCalculator,
      keyboardType: TextInputType.visiblePassword,
      autofillHints: autofillHints,
      forceState: forceState,
      backgroundColor: const Color(0xFFFFFFFF),
      focusBackgroundColor: const Color(0xFF1D2939),
      borderColor: const Color(0xFFFFFFFF),
      focusBorderColor: const Color(0xFFFFFFFF),
      focusRingColor: const Color(0xFF98A2B3),
      borderWidth: 1.0,
      borderRadius: 8.0,
      maxLines: 1,
      minLines: 1,
    );
  }
}


