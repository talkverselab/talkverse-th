import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';
import '../services/emoji_service.dart';
import '../services/known_words_store.dart';
import '../services/root_service.dart';
import '../services/cliff_service.dart';
import '../services/vocab_service.dart';
import '../widgets/thai_decor.dart';
import 'extra_edu_words_screen.dart';
import 'important_words_screen.dart';
import 'topic_vocab_screen.dart';
import 'vocab_screen.dart';
import '../core/l10n.dart';
import '../core/platform.dart';

/// 단어장 — 주제별 / 중요 단어(절벽 구간별) 두 갈래 + 추가 교육 단어(참고용, 가르치지 않음).
class VocabHubScreen extends StatefulWidget {
  const VocabHubScreen({super.key});

  @override
  State<VocabHubScreen> createState() => _VocabHubScreenState();
}

class _VocabHubScreenState extends State<VocabHubScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await VocabService.instance.ensureLoaded();
    await RootService.instance.ensureLoaded();
    await EmojiService.instance.ensureLoaded();
    await KnownWordsStore.load();
    await CliffService.instance.ensureLoaded();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final entries = VocabService.instance.entries;
    final topics = entries
        .map((e) => e.topic)
        .where((t) => t.isNotEmpty)
        .toSet();
    final important = VocabService.instance.standardEntries.length;
    final extra = VocabService.instance.extraEduEntries.length;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tr('단어장'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              trf('태국어 · {0}항목', [entries.length]),
              style: const TextStyle(fontSize: 10, letterSpacing: 2),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: tr('전체 검색'),
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const VocabScreen()),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.kluayMai),
            )
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
              children: [
                const LaiThaiDivider(height: 8),
                const SizedBox(height: 8),
                if (topics.length > 1) ...[
                  _HubCard(
                    emoji: '📚',
                    title: tr('주제별 단어'),
                    sub: trf('{0}주제 · 편별 타일 · 그림·체크박스', [topics.length]),
                    desc: tr('기본·음식·쇼핑·여행·교통… 상황별로 묶어 익혀요.'),
                    color: AppColors.kluayMaiDeep,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TopicVocabScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                _HubCard(
                  emoji: '⭐',
                  title: tr('중요 단어'),
                  sub: trf('절벽구간 L0~L4 + 표준 단어 · 최대 {0}단어', [important]),
                  desc: tr('회화 빈도 절벽구간 L0 → L4 → 교육부 표준 단어 순서로.'),
                  color: AppColors.thongDeep,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ImportantWordsScreen(),
                    ),
                  ),
                ),
                if (extra > 0) ...[
                  const SizedBox(height: 12),
                  _HubCard(
                    emoji: '📎',
                    title: tr('추가 교육 단어'),
                    sub: trf('교육부 기초 단어 중 단어장에 없는 {0}단어 · 참고용', [extra]),
                    desc: tr('회화에 거의 안 나와 본 과정에서는 일부러 가르치지 않는 단어예요.'),
                    color: AppColors.khramLight,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ExtraEduWordsScreen(),
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _HubCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String sub;
  final String desc;
  final Color color;
  final VoidCallback onTap;
  const _HubCard({
    required this.emoji,
    required this.title,
    required this.sub,
    required this.desc,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
        decoration: BoxDecoration(
          color: AppColors.cream,
          border: Border.all(color: color.withValues(alpha: 0.75), width: 1.4),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    sub,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.khram,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.khramLight,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: color),
          ],
        ),
      ),
    );
  }
}
