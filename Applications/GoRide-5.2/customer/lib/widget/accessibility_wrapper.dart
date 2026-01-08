import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// Accessibility wrapper widget for better screen reader support
class AccessibilityWrapper extends StatelessWidget {
  final Widget child;
  final String? label;
  final String? hint;
  final bool? button;
  final bool? header;
  final bool? image;
  final String? value;
  final bool excludeSemantics;

  const AccessibilityWrapper({
    super.key,
    required this.child,
    this.label,
    this.hint,
    this.button,
    this.header,
    this.image,
    this.value,
    this.excludeSemantics = false,
  });

  @override
  Widget build(BuildContext context) {
    if (excludeSemantics) {
      return ExcludeSemantics(child: child);
    }

    return Semantics(
      label: label,
      hint: hint,
      button: button,
      header: header,
      image: image,
      value: value,
      child: child,
    );
  }
}

/// Accessible button wrapper
class AccessibleButton extends StatelessWidget {
  final Widget child;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;
  final bool enabled;

  const AccessibleButton({
    super.key,
    required this.child,
    required this.label,
    this.hint,
    this.onPressed,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      hint: hint,
      button: true,
      enabled: enabled,
      child: child,
    );
  }
}

/// Accessible text field wrapper
class AccessibleTextField extends StatelessWidget {
  final Widget child;
  final String label;
  final String? hint;
  final String? value;
  final bool? readOnly;

  const AccessibleTextField({
    super.key,
    required this.child,
    required this.label,
    this.hint,
    this.value,
    this.readOnly,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      hint: hint,
      value: value,
      readOnly: readOnly,
      textField: true,
      child: child,
    );
  }
}

