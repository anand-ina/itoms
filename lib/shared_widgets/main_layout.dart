import 'package:flutter/material.dart';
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
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFEEF3F4),
      appBar: CustomHeader(
        onMenuPressed: () {
          _scaffoldKey.currentState?.openDrawer();
        },
      ),
      drawer: Drawer(
        child: SafeArea(
          top: true,
          bottom: true,
          child: CustomDrawer(currentRoute: widget.currentRoute),
        ),
      ),
      body: SafeArea(
        top: true,
        bottom: true,
        child: SingleChildScrollView(
          controller: widget.scrollController,
          padding: const EdgeInsets.all(16),
          child: widget.child,
        ),
      ),
    );
  }
}
