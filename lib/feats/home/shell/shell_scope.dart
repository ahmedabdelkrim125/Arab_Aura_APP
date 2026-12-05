import 'package:flutter/widgets.dart';

/// Index of the "Explore" tab in the customer shell.
const int customerExploreTab = 1;

const int customerCartTab = 2;

/// Lets pages inside a tab ask the shell to switch tabs
/// (e.g. the Home search bar opening Explore).
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.selectTab, required super.child});

  final ValueChanged<int> selectTab;

  static ShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShellScope>();
  }

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}
