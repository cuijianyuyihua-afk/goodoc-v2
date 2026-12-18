import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_store.dart';
import 'services/demo_api.dart';

import 'screens/guide_screen.dart';
import 'screens/home_screen.dart';
import 'screens/medication_screen.dart';
import 'screens/records_screen.dart';
import 'widgets/common.dart';

void main() => runApp(const GoodocV2App());

class GoodocV2App extends StatelessWidget {
  const GoodocV2App({super.key, this.api});
  final DemoApi? api;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => AppStore(api ?? DemoApi())..loadPlans(),
        child: MaterialApp(
          title: '굿닥 v2 | 수업용 독립 프로토타입',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: brandBlue),
            scaffoldBackgroundColor: backgroundColor,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: darkNavy,
              elevation: 0,
              surfaceTintColor: Colors.white,
              titleTextStyle: TextStyle(
                color: darkNavy,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            cardTheme: CardThemeData(
              color: Colors.white,
              surfaceTintColor: Colors.white,
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
                side: BorderSide(color: Color(0xFFE1E8F1)),
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: brandBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          home: const GoodocShell(),
        ),
      );
}

class GoodocShell extends StatelessWidget {
  const GoodocShell({super.key});
  static const _names = ['홈', '진료기록', '쉬운 의료 설명', '복약 정보'];
  static const _navNames = ['홈', '진료기록', '의료설명', '복약정보'];
  static const _icons = [
    Icons.home_outlined,
    Icons.description_outlined,
    Icons.translate_outlined,
    Icons.medication_outlined,
  ];
  static const _selectedIcons = [
    Icons.home_rounded,
    Icons.description_rounded,
    Icons.translate_rounded,
    Icons.medication_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final selected = store.page;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final screens = [
      const HomeScreen(),
      const RecordsScreen(),
      const GuideScreen(),
      const MedicationScreen(),
    ];
    return Scaffold(
      // A-1: AppBar — 화면명/현재 위치 (P07, design annotation)
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 31,
              height: 31,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: brandBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'g',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 23,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                selected == 0 ? '굿닥 v2' : _names[selected],
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: '의료 정보 주의',
            onPressed: () => showMedicalWarning(context),
            icon: const Icon(Icons.info_outline_rounded, color: brandBlue),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Row(
          children: [
            if (wide) ...[
              // Wide-screen adaptation: NavigationRail instead of bottom bar.
              NavigationRail(
                backgroundColor: Colors.white,
                selectedIndex: selected,
                labelType: NavigationRailLabelType.all,
                onDestinationSelected: store.selectPage,
                destinations: List.generate(
                  4,
                  (i) => NavigationRailDestination(
                    icon: Icon(_icons[i]),
                    selectedIcon: Icon(_selectedIcons[i]),
                    label: Text(_names[i]),
                  ),
                ),
              ),
              const VerticalDivider(width: 1, thickness: 1),
            ],
            Expanded(child: screens[selected]),
          ],
        ),
      ),
      // A-7: BottomNavigationBar — 진료기록 전용 탭 (P07)
      bottomNavigationBar: wide
          ? null
          : BottomNavigationBar(
              currentIndex: selected,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: brandBlue,
              unselectedItemColor: Colors.blueGrey,
              showUnselectedLabels: true,
              selectedFontSize: 11,
              unselectedFontSize: 11,
              onTap: store.selectPage,
              items: List.generate(
                4,
                (i) => BottomNavigationBarItem(
                  icon: Icon(_icons[i]),
                  activeIcon: Icon(_selectedIcons[i]),
                  label: _navNames[i],
                ),
              ),
            ),
    );
  }
}
