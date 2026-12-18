import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_store.dart';
import 'medication_screen.dart';

import '../widgets/common.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              const DemoNotice(),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF246BEF), Color(0xFF60A8FF)],
                  ),
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '내 진료 정보, 한눈에',
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      '진료기록 · 처방 · 진료비 · 조제비를 한 곳에서 확인하세요.',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: brandBlue,
                      ),
                      onPressed: () => context.read<AppStore>().selectPage(1),
                      icon: const Icon(Icons.description_outlined),
                      label: const Text('진료기록 바로가기'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              TodayPlanSummary(
                onOpen: () => context.read<AppStore>().selectPage(3),
              ),
              const SizedBox(height: 25),
              const SectionTitle('빠른 메뉴'),
              const SizedBox(height: 15),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth > 700;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _QuickMenu(
                        icon: Icons.receipt_long_outlined,
                        title: '진료기록',
                        width: wide ? 220 : (constraints.maxWidth - 12) / 2,
                        description: '통합 조회',
                        onTap: () =>
                            context.read<AppStore>().selectPage(1, filter: 0),
                      ),
                      _QuickMenu(
                        icon: Icons.account_balance_wallet_outlined,
                        title: '비용 확인',
                        width: wide ? 220 : (constraints.maxWidth - 12) / 2,
                        description: '진료비 + 조제비',
                        onTap: () =>
                            context.read<AppStore>().selectPage(1, filter: 3),
                      ),
                      _QuickMenu(
                        icon: Icons.translate,
                        title: '의료 설명',
                        width: wide ? 220 : (constraints.maxWidth - 12) / 2,
                        description: '쉬운 한국어 · 영어',
                        onTap: () => context.read<AppStore>().selectPage(2),
                      ),
                      _QuickMenu(
                        icon: Icons.medication_outlined,
                        title: '복약 일정',
                        width: wide ? 220 : (constraints.maxWidth - 12) / 2,
                        description: '일정 추가 및 확인',
                        onTap: () => context.read<AppStore>().selectPage(3),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        '굿닥 v2에서 달라진 점',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 17),
                      ),
                      SizedBox(height: 12),
                      _FeatureRow(
                        Icons.check_circle_outline,
                        '진료기록 전용 탭에서 기록 빠르게 찾기',
                      ),
                      _FeatureRow(
                        Icons.check_circle_outline,
                        '진료비와 조제비를 한 카드에 함께 표시',
                      ),
                      _FeatureRow(
                        Icons.check_circle_outline,
                        '쉬운 의료 설명과 영어 참고 문구 제공',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow(this.icon, this.title);
  final IconData icon;
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 20, color: brandBlue),
            const SizedBox(width: 9),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );
}

class _QuickMenu extends StatelessWidget {
  const _QuickMenu({
    required this.icon,
    required this.title,
    required this.width,
    required this.description,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String description;
  final double width;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: 129,
        child: Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: brandBlue, size: 28),
                  const Spacer(),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    description,
                    style:
                        const TextStyle(fontSize: 11, color: Colors.blueGrey),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
