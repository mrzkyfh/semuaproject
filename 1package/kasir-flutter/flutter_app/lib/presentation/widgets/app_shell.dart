import 'package:flutter/material.dart';

/// Marker widget - when screens are embedded inside MainShell,
/// AppShell becomes a transparent pass-through.
class _ShellScope extends InheritedWidget {
  const _ShellScope({required super.child});

  static bool of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShellScope>() != null;
  }

  @override
  bool updateShouldNotify(_ShellScope old) => false;
}

/// AppShell is used by individual screens.
/// When embedded inside MainShell it becomes a transparent pass-through.
/// When used standalone (e.g. during testing) it renders a minimal scaffold.
class AppShell extends StatelessWidget {
  final Widget child;
  final String currentRoute;

  const AppShell({
    super.key,
    required this.child,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    // If already inside MainShell, just return the child directly
    if (_ShellScope.of(context)) {
      return child;
    }

    // Standalone fallback (shouldn't happen in normal usage)
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: child,
    );
  }
}

/// Wrap this around the content area inside MainShell
/// so that AppShell widgets inside screens become transparent.
class ShellScope extends StatelessWidget {
  final Widget child;
  const ShellScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return _ShellScope(child: child);
  }
}
