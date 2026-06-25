import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:presen_app/core/components/custom_bottom_bar.dart';

class MainWrapper extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainWrapper({super.key, required this.navigationShell});

  static final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      right: false,
      left: false,
      child: Scaffold(
        key: scaffoldKey,
        extendBody: true,
        resizeToAvoidBottomInset: false,
        body: navigationShell,
        bottomNavigationBar: CustomBottomBar(
          currentIndex: navigationShell.currentIndex,
          onTap: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
        ),
      ),
    );
  }
}
