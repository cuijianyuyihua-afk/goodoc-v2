import 'package:flutter/material.dart';

import '../providers/app_store.dart';

const brandBlue = Color(0xFF246BEF);
const paleBlue = Color(0xFFEFF5FF);
const backgroundColor = Color(0xFFF6F8FC);
const darkNavy = Color(0xFF14243F);

String won(int amount) {
  final digits = amount.toString();
  final result = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) result.write(',');
    result.write(digits[i]);
  }
  return '${result.toString()}원';
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: darkNavy,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),
          ],
        ],
      );
}

class DemoNotice extends StatelessWidget {
  const DemoNotice({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: paleBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline_rounded, color: brandBlue, size: 17),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                '수업용 독립 프로토타입 · 실제 서비스와 무관하며 모든 정보는 가상 데이터입니다.',
                style: TextStyle(fontSize: 11, color: darkNavy),
              ),
            ),
          ],
        ),
      );
}

class ColoredLabel extends StatelessWidget {
  const ColoredLabel(this.text, {super.key, this.icon});
  final String text;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: paleBlue,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: brandBlue),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 12,
                  color: brandBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
}

class KeyValue extends StatelessWidget {
  const KeyValue({
    super.key,
    required this.label,
    required this.value,
    this.emphasis = false,
  });
  final String label;
  final String value;
  final bool emphasis;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: emphasis ? FontWeight.w800 : FontWeight.w600,
              color: emphasis ? brandBlue : darkNavy,
            ),
          ),
        ],
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    required this.icon,
    this.action,
  });
  final String message;
  final IconData icon;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.blueGrey.shade200, size: 64),
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.blueGrey),
              ),
              if (action != null) ...[const SizedBox(height: 16), action!],
            ],
          ),
        ),
      );
}

void showMedicalWarning(BuildContext context) {
  // P05: Error prevention — do not treat translated text as a medical order.
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.verified_user_outlined, color: brandBlue),
          SizedBox(width: 8),
          Text('의료 정보 주의'),
        ],
      ),
      content: const Text(
        '쉬운 설명과 영어 안내는 이해를 돕는 참고용입니다. 의료적 판단이나 복약 방법은 반드시 원문, 처방전, 의료진 또는 약사의 안내를 우선하세요.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('확인'),
        ),
      ],
    ),
  );
}

// Week 11 / A1: animation conveys a state change, respects Reduce Motion.
Duration motionDuration(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

class QueryView<T> extends StatelessWidget {
  const QueryView({
    super.key,
    required this.query,
    required this.onRetry,
    required this.emptyMessage,
    required this.builder,
  });
  final QueryState<T> query;
  final VoidCallback onRetry;
  final String emptyMessage;
  final Widget Function(List<T>) builder;

  @override
  Widget build(BuildContext context) {
    Widget child;
    switch (query.status) {
      case LoadStatus.idle:
      case LoadStatus.loading:
        child = const Padding(
          key: ValueKey('loading'),
          padding: EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('불러오는 중...'),
              ],
            ),
          ),
        );
        break;
      case LoadStatus.error:
        child = EmptyState(
          key: const ValueKey('error'),
          icon: Icons.wifi_off,
          message: '데이터를 불러오지 못했습니다.\n서버 실행 및 연결을 확인하세요.\n${query.error ?? ''}',
          action: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('다시 시도'),
          ),
        );
        break;
      case LoadStatus.ready:
        child = query.items.isEmpty
            ? EmptyState(
                key: const ValueKey('empty'),
                icon: Icons.folder_open,
                message: emptyMessage,
              )
            : KeyedSubtree(
                key: const ValueKey('ready'),
                child: builder(query.items),
              );
        break;
    }
    return AnimatedSwitcher(duration: motionDuration(context), child: child);
  }
}
