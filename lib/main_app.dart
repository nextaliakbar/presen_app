import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/router/app_route.dart';
import 'package:sizer/sizer.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return MaterialApp.router(
          title: "Presen App",
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            const Locale('id', 'ID'),
            const Locale('en', 'US'),
          ],
          locale: const Locale('id', 'ID'),
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: "Poppins",
            useMaterial3: true,
            textSelectionTheme: TextSelectionThemeData(
              cursorColor: AppColor.actionTeal,
              selectionColor: AppColor.actionTeal.withOpacity(0.3),
              selectionHandleColor: AppColor.actionTeal,
            ),
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColor.actionTeal,
              primary: AppColor.actionTeal,
            ),
          ),
          builder: (context, child) {
            final mediaQueryData = MediaQuery.of(context);

            final scale = mediaQueryData.textScaler.clamp(
              minScaleFactor: 1.0,
              maxScaleFactor: 1.1,
            );

            return MediaQuery(
              data: mediaQueryData.copyWith(textScaler: scale),
              child: child!,
            );
          },
          routerConfig: AppRoute.router,
        );
      },
    );
  }
}
