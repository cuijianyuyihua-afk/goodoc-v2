import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/demo_models.dart';
import '../providers/app_store.dart';
import '../widgets/common.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 930),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const DemoNotice(),
            const SizedBox(height: 20),
            const SectionTitle(
              '쉬운 의료 설명',
              subtitle: '전문 용어를 쉬운 한국어와 참고용 영어로 확인하세요.',
            ),
            const SizedBox(height: 13),
            Card(
              child: SwitchListTile(
                secondary: const Icon(
                  Icons.language_outlined,
                  color: brandBlue,
                ),
                title: const Text('영어 참고 문구 함께 보기'),
                value: store.showEnglish,
                onChanged: store.setEnglish,
              ),
            ),
            const SizedBox(height: 16),
            QueryView<MedicalTerm>(
              query: store.terms,
              onRetry: store.loadTerms,
              emptyMessage: '등록된 용어가 없습니다.',
              builder: (terms) => LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 650;
                  return Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      for (final term in terms)
                        SizedBox(
                          width: wide
                              ? (constraints.maxWidth - 14) / 2
                              : constraints.maxWidth,
                          child: _TermCard(term: term),
                        ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.tonalIcon(
              onPressed: () => showMedicalWarning(context),
              icon: const Icon(Icons.warning_amber_outlined),
              label: const Text('의료 번역·설명 사용 시 주의사항'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TermCard extends StatelessWidget {
  const _TermCard({required this.term});
  final MedicalTerm term;
  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final expanded = store.expandedTerms.contains(term.id);
    return AnimatedContainer(
      duration: motionDuration(context),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: expanded ? brandBlue : const Color(0xFFE1E8F1),
          width: expanded ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
              type: MaterialType.transparency,
              child: ListTile(
                leading:
                    const Icon(Icons.auto_stories_outlined, color: brandBlue),
                title: Text(
                  term.term,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(expanded ? '설명 접기' : '설명 펼치기'),
                trailing:
                    Icon(expanded ? Icons.expand_less : Icons.expand_more),
                onTap: () => store.toggleTerm(term.id),
              )),
          AnimatedSize(
            duration: motionDuration(context),
            alignment: Alignment.topCenter,
            curve: Curves.easeOut,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(term.simple),
                        AnimatedSwitcher(
                          duration: motionDuration(context),
                          child: store.showEnglish
                              ? Padding(
                                  key: const ValueKey('en'),
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text(
                                    'EN: ${term.english}',
                                    style: const TextStyle(
                                      color: brandBlue,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(key: ValueKey('ko')),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '참고용 · 의학적 판단은 의료진에게 확인하세요.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
