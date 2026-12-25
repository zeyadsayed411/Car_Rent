import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'features/dashboard/presentation/dashboard_page.dart';

void main() => runApp(const FleetOpsApp());

class FleetOpsApp extends StatelessWidget {
  const FleetOpsApp({super.key});

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
        designSize: const Size(1280, 1024),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FleetOps',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0369A1)),
          scaffoldBackgroundColor: const Color(0xFFF7F9FB),
          fontFamily: 'Arial',
        ),
        home: child,
      ),
        child: const DashboardPage(),
      );
}
