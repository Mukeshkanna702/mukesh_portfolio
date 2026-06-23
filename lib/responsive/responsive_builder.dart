import 'package:flutter/material.dart';
import 'device_type.dart';

class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, DeviceType deviceType, Size size) builder;

  const ResponsiveBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = MediaQuery.of(context).size;
        final deviceType = DeviceTypeHelper.of(context);
        return builder(context, deviceType, size);
      },
    );
  }
}

class Responsive extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final Widget? ultraWide;

  const Responsive({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.ultraWide,
  });

  @override
  Widget build(BuildContext context) {
    final dt = DeviceTypeHelper.of(context);
    switch (dt) {
      case DeviceType.mobileSmall:
      case DeviceType.mobileLarge:
        return mobile;
      case DeviceType.tablet:
        return tablet ?? mobile;
      case DeviceType.laptop:
      case DeviceType.desktop:
        return desktop ?? tablet ?? mobile;
      case DeviceType.ultraWide:
      case DeviceType.tv:
        return ultraWide ?? desktop ?? tablet ?? mobile;
    }
  }
}

class SectionWrapper extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;

  const SectionWrapper({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final isMobile = DeviceTypeHelper.isMobile(context);
    final maxWidth = DeviceTypeHelper.contentMaxWidth(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(
            horizontal: isMobile ? 24 : 64,
            vertical: 80,
          ),
          child: child,
        ),
      ),
    );
  }
}
