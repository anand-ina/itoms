import 'package:flutter/material.dart';
import '../app/theme/app_theme.dart';
import '../core/widgets/brand_pattern_background.dart';
import 'custom_header.dart';
import 'custom_drawer.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  final String currentRoute;
  final ScrollController? scrollController;

  const MainLayout({
    super.key,
    required this.child,
    required this.currentRoute,
    this.scrollController,
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return BrandPatternBackground(
      backgroundColor: AppTheme.surfaceTint,
      intensity: 0.65,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.transparent,
        appBar: CustomHeader(
          onMenuPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        drawer: Drawer(
          child: SafeArea(
            top: false,
            bottom: true,
            child: CustomDrawer(currentRoute: widget.currentRoute),
          ),
        ),
        body: SafeArea(
          top: false,
          bottom: true,
          child: SingleChildScrollView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
