import 'package:flutter/widgets.dart';

bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 900;

bool isTablet(BuildContext context) => MediaQuery.sizeOf(context).width >= 650;

class ResponsivePadding extends StatelessWidget {
  const ResponsivePadding({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= 1200
        ? 64.0
        : width >= 700
        ? 32.0
        : 20.0;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 28),
      child: child,
    );
  }
}
