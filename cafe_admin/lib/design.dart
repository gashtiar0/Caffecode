import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// ناوەڕۆک لە شاشەی پان (تابلێت و کۆمپیوتەر) زیاد لە پێویست پان نابێت.
const double kMaxContentWidth = 1180;

class CenteredContent extends StatelessWidget {
  final Widget child;
  const CenteredContent({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: kMaxContentWidth), child: child),
      );
}

/// هەمان پانی، بۆ یەک ڕیز لەژێر سەردێڕ.
class CenteredContentRow extends StatelessWidget {
  final Widget child;
  const CenteredContentRow({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Center(
        heightFactor: 1,
        child: Container(
          constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: child,
        ),
      );
}

/// سەردێڕی سەوزی خڕ کە هەموو بەشەکان بەکاری دەهێنن.
class PageHeader extends StatelessWidget {
  final String title;
  final Widget? subtitle;
  final List<Widget> actions;
  final Widget? child;
  const PageHeader({super.key, required this.title, this.subtitle, this.actions = const [], this.child});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: AppColors.green,
          gradient: RadialGradient(
            center: Alignment(0.8, -1),
            radius: 1.3,
            colors: [Color(0xFF35664C), AppColors.green],
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
        ),
        child: SafeArea(
          bottom: false,
          child: CenteredContent(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                height: 1.4,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (subtitle != null)
                              DefaultTextStyle.merge(
                                style: const TextStyle(color: Color(0xFFD5E0D9), fontSize: 13),
                                child: subtitle!,
                              ),
                          ],
                        ),
                      ),
                      for (final action in actions) ...[const SizedBox(width: 8), action],
                    ],
                  ),
                  if (child != null) ...[const SizedBox(height: 16), child!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// دوگمەی خڕی ناو سەردێڕ.
class HeaderButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool highlighted;
  const HeaderButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 22),
        style: IconButton.styleFrom(
          fixedSize: const Size(46, 46),
          backgroundColor: highlighted ? AppColors.gold : Colors.white.withValues(alpha: 0.13),
          foregroundColor: highlighted ? const Color(0xFF1B1206) : Colors.white,
        ),
      );
}

/// هەڵبژاردنی خڕ، بۆ فلتەرەکان.
class PillTabs<T> extends StatelessWidget {
  final Map<T, String> items;
  final T selected;
  final ValueChanged<T> onSelected;
  final bool onDark;

  /// بۆ فۆڕمەکان: هەموو هەڵبژاردنەکان بەیەکەوە دەردەکەون، بەبێ ڕاکێشان.
  final bool wrap;
  const PillTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
    this.onDark = false,
    this.wrap = false,
  });

  @override
  Widget build(BuildContext context) {
    final pills = [
          for (final entry in items.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Semantics(
                button: true,
                selected: entry.key == selected,
                child: InkWell(
                  borderRadius: BorderRadius.circular(99),
                  onTap: () => onSelected(entry.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: entry.key == selected
                          ? (onDark ? AppColors.cream : AppColors.green)
                          : (onDark ? Colors.white.withValues(alpha: 0.12) : AppColors.card),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: entry.key == selected
                            ? (onDark ? AppColors.green : Colors.white)
                            : (onDark ? Colors.white : AppColors.text),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    ];
    return wrap
        ? Wrap(runSpacing: 8, children: pills)
        : SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: pills));
  }
}

/// هێڵی پچڕپچڕ، وەک پسووڵەی کافێ.
class DashedLine extends StatelessWidget {
  const DashedLine({super.key});

  @override
  Widget build(BuildContext context) =>
      const SizedBox(height: 1.5, width: double.infinity, child: CustomPaint(painter: _DashPainter()));
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD8CAB8)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (double x = 0; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => false;
}

/// دەرکەوتنی نەرم. ئەگەر جوڵە لە مۆبایلەکەدا کوژابێتەوە، یەکسەر دەردەکەوێت.
class Appear extends StatelessWidget {
  final Widget child;
  const Appear({super.key, required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        child: child,
        builder: (_, t, child) =>
            Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 18 * (1 - t)), child: child)),
      );
}

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyView({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // هەمان شێوەی دەرگای کەوانەیی مینیوی کڕیار
              Container(
                width: 130,
                height: 160,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.sand,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(70), bottom: Radius.circular(20)),
                ),
                child: Icon(icon, size: 62, color: AppColors.green),
              ),
              const SizedBox(height: 18),
              Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.muted),
              ),
            ],
          ),
        ),
      );
}

class NavItem {
  final IconData icon;
  final String label;
  const NavItem(this.icon, this.label);
}

/// ناڤیگەیشنی مەلەوان: لە مۆبایل لە خوارەوە، لە شاشەی پان لە تەنیشتەوە.
class FloatingNav extends StatelessWidget {
  final List<NavItem> items;
  final int index;
  final int badge;
  final ValueChanged<int> onTap;
  final bool vertical;
  const FloatingNav({
    super.key,
    required this.items,
    required this.index,
    required this.badge,
    required this.onTap,
    this.vertical = false,
  });

  @override
  Widget build(BuildContext context) {
    final children = [for (var i = 0; i < items.length; i++) _item(i)];
    final bar = Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(color: AppColors.green.withValues(alpha: 0.35), blurRadius: 26, offset: const Offset(0, 10)),
        ],
      ),
      child: vertical
          ? Column(mainAxisSize: MainAxisSize.min, children: children)
          : Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: children),
    );

    return SafeArea(
      top: vertical,
      child: Padding(
        padding: vertical ? const EdgeInsets.all(16) : const EdgeInsets.fromLTRB(16, 6, 16, 14),
        child: vertical
            ? Center(widthFactor: 1, child: bar)
            : Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: bar)),
      ),
    );
  }

  Widget _item(int i) {
    final selected = i == index;
    final color = selected ? AppColors.green : const Color(0xFFC9D6CE);
    final icon = Badge(
      isLabelVisible: i == 0 && badge > 0,
      backgroundColor: AppColors.gold,
      textColor: const Color(0xFF1B1206),
      label: Text('$badge'),
      child: Icon(items[i].icon, color: color, size: 25),
    );
    final label = Text(
      items[i].label,
      maxLines: 1,
      style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: vertical ? 11 : 14),
    );

    final item = Semantics(
      key: ValueKey('nav-$i'),
      button: true,
      selected: selected,
      label: items[i].label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () => onTap(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: vertical ? 72 : 54,
          width: vertical ? 86 : null,
          padding: EdgeInsets.symmetric(horizontal: vertical ? 4 : 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.cream : AppColors.cream.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(30),
          ),
          child: vertical
              ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [icon, const SizedBox(height: 4), label])
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    if (selected) ...[
                      const SizedBox(width: 9),
                      Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: label)),
                    ],
                  ],
                ),
        ),
      ),
    );
    if (vertical) return item;

    // بەشە هەڵبژێردراوەکە بە نەرمی پان دەبێتەوە، بەبێ دەرچوون لە شاشەی بچووک
    return TweenAnimationBuilder<double>(
      tween: Tween(end: selected ? 2.4 : 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      child: item,
      builder: (_, flex, child) => Expanded(flex: (flex * 100).round(), child: child!),
    );
  }
}
