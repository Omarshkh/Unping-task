import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// === Content from base_toggle.dart ===
class ToggleSwitch extends StatefulWidget {
  /// Current state of the switch
  final bool value;

  /// Callback when toggled
  final ValueChanged<bool> onChanged;

  /// Track color when ON
  final Color activeColor;

  /// Track color when OFF
  final Color inactiveColor;

  /// Thumb color
  final Color thumbColor;

  /// Toggle size variant
  final ToggleSize size;

  /// Whether the toggle is disabled
  /// When true:
  /// - The toggle cannot be interacted with (tapping is ignored)
  /// - The track is dimmed to indicate a disabled state
  final bool isDisabled;

  /// Animation duration for state changes
  final Duration animationDuration;

  /// Focus ring color (for focus state shadow)
  final Color focusRingColor;

  /// Focus ring width (for focus state shadow)
  final double focusRingWidth;

  /// Optional label text displayed next to the toggle
  final String? label;

  /// Optional description text displayed below the label
  final String? description;

  final TextStyle? labelStyle;
  final TextStyle? descriptionStyle;

  /// Space between toggle and text
  final double spacing;

  /// Opacity when disabled
  final double disabledOpacity;

  /// Force a specific visual state regardless of current conditions.
  /// When provided, this overrides [_currentVisualState].
  final ToggleVisualState? forceVisualState;

  const ToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor = const Color(0xFF647690),
    this.inactiveColor = const Color(0xFF475467),
    this.thumbColor = const Color(0xFF98A2B3),
    this.size = ToggleSize.md,
    this.isDisabled = false,
    this.animationDuration = const Duration(milliseconds: 200),
    this.focusRingColor = const Color(0xFFFCFCFD),
    this.focusRingWidth = 3.0,
    this.label,
    this.description,
    this.labelStyle,
    this.descriptionStyle,
    this.spacing = 8.0,
    this.disabledOpacity = 0.4,
    this.forceVisualState,
  });

  @override
  State<ToggleSwitch> createState() => _ToggleSwitchState();
}

class _ToggleSwitchState extends State<ToggleSwitch>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late FocusNode _focusNode;

  // Map ToggleSize → actual dimensions
  double get _trackWidth {
    switch (widget.size) {
      case ToggleSize.sm:
        return 36;
      case ToggleSize.md:
        return 50;
      case ToggleSize.lg:
        return 64;
    }
  }

  double get _trackHeight {
    switch (widget.size) {
      case ToggleSize.sm:
        return 20;
      case ToggleSize.md:
        return 28;
      case ToggleSize.lg:
        return 36;
    }
  }

  double get _thumbSize {
    switch (widget.size) {
      case ToggleSize.sm:
        return 14;
      case ToggleSize.md:
        return 20;
      case ToggleSize.lg:
        return 28;
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
      value: widget.value ? 1.0 : 0.0,
    );
    _focusNode = FocusNode()..addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant ToggleSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      widget.value ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // Determines the current state of the toggle.
  void _toggle() {
    if (!widget.isDisabled) widget.onChanged(!widget.value);
  }

  // Determines the current visual state of the toggle.
  ToggleVisualState get _currentVisualState {
    if (widget.forceVisualState != null) {
      return widget.forceVisualState!;
    }

    if (widget.isDisabled) return ToggleVisualState.disabled;
    if (_focusNode.hasFocus) return ToggleVisualState.focused;
    return ToggleVisualState.normal;
  }

  @override
  Widget build(BuildContext context) {
    final toggleWidget = Focus(
      focusNode: _focusNode,
      // Handle keyboard input
      onKeyEvent: (node, event) {
        // coverage:ignore-start
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.enter ||
              event.logicalKey == LogicalKeyboardKey.space) {
            _toggle();
            return KeyEventResult.handled;
          }
        }

        return KeyEventResult.ignored;
        // coverage:ignore-end
      },
      child: GestureDetector(
        onTap: _toggle,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Determine track color
            final trackColor = _currentVisualState == ToggleVisualState.disabled
                ? widget.inactiveColor.withValues(
                    alpha: (widget.disabledOpacity * 255).round().toDouble(),
                  )
                : Color.lerp(
                    widget.inactiveColor,
                    widget.activeColor,
                    _controller.value,
                  );

            return Container(
              width: _trackWidth,
              height: _trackHeight,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: trackColor,
                borderRadius: BorderRadius.circular(_trackHeight / 2),
                border: _currentVisualState == ToggleVisualState.focused
                    ? Border.all(
                        color: widget.focusRingColor,
                        width: widget.focusRingWidth)
                    : null,
              ),
              child: Align(
                alignment: Alignment.lerp(
                  Alignment.centerLeft,
                  Alignment.centerRight,
                  _controller.value,
                )!,
                child: Container(
                  width: _thumbSize,
                  height: _thumbSize,
                  decoration: BoxDecoration(
                    color: widget.thumbColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color.fromRGBO(0, 0, 0, 0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    // If no label or description, return just the toggle
    if (widget.label == null && widget.description == null) {
      return toggleWidget;
    }

    // Build label + description
    final textWidgets = <Widget>[];
    if (widget.label != null) {
      textWidgets.add(Text(
        widget.label!,
        style: widget.labelStyle ??
            TextStyle(fontSize: 14, fontWeight: FontWeight.w500).copyWith(
              color:
                  widget.isDisabled ? const Color(0xFF667085) : const Color(0xFFFFFFFF),
            ),
      ));
    }
    if (widget.description != null) {
      if (textWidgets.isNotEmpty) textWidgets.add(SizedBox(height: 4));
      textWidgets.add(Text(
        widget.description!,
        style: widget.descriptionStyle ??
            TextStyle(fontSize: 14, fontWeight: FontWeight.w400).copyWith(
              color:
                  widget.isDisabled ? const Color(0xFF667085) : const Color(0xFFFFFFFF),
            ),
      ));
    }

    return GestureDetector(
      onTap: _toggle,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          toggleWidget,
          SizedBox(width: widget.spacing),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: textWidgets,
            ),
          ),
        ],
      ),
    );
  }
}


// === Content from toggle_types.dart ===
enum ToggleSize {
  /// Small Toggle - compact size
  sm,

  /// Medium Toggle - default size
  md,

  /// Large Toggle - expanded size
  lg,
}

/// Toggle visual states (for styling)
enum ToggleVisualState {
  /// Normal state - default appearance
  normal,

  /// Focused state - when toggle has keyboard focus
  focused,

  /// Disabled state - when toggle is not interactive
  disabled,
}


// === Content from toggle_variants.dart ===
class Toggles {
  // coverage:ignore-start
  Toggles._();
  // coverage:ignore-end

  /// Basic switch toggle variant
  static Widget switchToggle({
    required bool value,
    required ValueChanged<bool> onChanged,
    String? label,
    String? description,
    ToggleSize size = ToggleSize.md,
    bool isDisabled = false,
    Color activeColor = const Color(0xFF647690),
    Color inactiveColor = const Color(0xFF475467),
    Color thumbColor = const Color(0xFF98A2B3),
    Duration animationDuration = const Duration(milliseconds: 200),
    Color focusRingColor = const Color(0xFFFCFCFD),
    double focusRingWidth = 3.0,
    TextStyle? labelStyle,
    TextStyle? descriptionStyle,
    double spacing = 8.0,
    double disabledOpacity = 0.4,
    final ToggleVisualState? forceVisualState,
  }) {
    return ToggleSwitch(
      value: value,
      onChanged: onChanged,
      label: label,
      description: description,
      size: size,
      isDisabled: isDisabled,
      activeColor: activeColor,
      inactiveColor: inactiveColor,
      thumbColor: thumbColor,
      animationDuration: animationDuration,
      focusRingColor: focusRingColor,
      focusRingWidth: focusRingWidth,
      labelStyle: labelStyle,
      descriptionStyle: descriptionStyle,
      spacing: spacing,
      disabledOpacity: disabledOpacity,
      forceVisualState: forceVisualState,
    );
  }
}


