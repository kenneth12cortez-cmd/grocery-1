import 'package:material_ui/material_ui.dart';

enum AppStatusTone { positive, warning, neutral }

class AppPrimaryAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData icon;

  const AppPrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.add,
  });

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onPressed,
    icon: Icon(icon),
    label: Text(label),
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  );
}

class AppPrimaryFab extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData icon;

  const AppPrimaryFab({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.add,
  });

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    onPressed: onPressed,
    icon: Icon(icon),
    label: Text(label),
    backgroundColor: const Color(0xFF10B981),
    foregroundColor: Colors.white,
    elevation: 3,
    shape: const StadiumBorder(),
  );
}

class AppEntityCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? content;
  final VoidCallback? onTap;
  final bool headerOnlyTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  const AppEntityCard({
    super.key,
    required this.emoji,
    required this.title,
    this.subtitle,
    this.trailing,
    this.content,
    this.onTap,
    this.headerOnlyTap = false,
    this.padding = const EdgeInsets.all(14),
    this.margin = const EdgeInsets.only(bottom: 10),
  });

  @override
  Widget build(BuildContext context) {
    final header = Row(
      children: [
        CircleAvatar(
          backgroundColor: const Color(0xFFE6F7EF),
          child: Text(emoji, style: const TextStyle(fontSize: 24)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: trailing!,
          ),
        ],
      ],
    );
    final cardContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (headerOnlyTap)
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: header,
            ),
          )
        else
          header,
        if (content != null) ...[const SizedBox(height: 12), content!],
      ],
    );

    return Card(
      margin: margin,
      child: headerOnlyTap || onTap == null
          ? Padding(padding: padding, child: cardContent)
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(padding: padding, child: cardContent),
            ),
    );
  }
}

class AppMetric {
  final String label;
  final String value;
  final String? detail;
  final IconData? icon;

  const AppMetric({
    required this.label,
    required this.value,
    this.detail,
    this.icon,
  });
}

class AppMetricStrip extends StatelessWidget {
  final List<AppMetric> metrics;

  const AppMetricStrip({super.key, required this.metrics})
    : assert(metrics.length >= 2 && metrics.length <= 3);

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          for (var index = 0; index < metrics.length; index++) ...[
            if (index > 0)
              SizedBox(
                height: 56,
                child: VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            Expanded(child: _MetricCell(metric: metrics[index])),
          ],
        ],
      ),
    ),
  );
}

class _MetricCell extends StatelessWidget {
  final AppMetric metric;

  const _MetricCell({required this.metric});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 5),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (metric.icon != null) ...[
          CircleAvatar(
            radius: 19,
            backgroundColor: const Color(0xFFE6F7EF),
            child: Icon(metric.icon, size: 19, color: const Color(0xFF059669)),
          ),
          const SizedBox(height: 7),
        ],
        SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              metric.value,
              maxLines: 1,
              style: const TextStyle(
                color: Color(0xFF047857),
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          metric.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF53645A),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (metric.detail != null && metric.detail!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            metric.detail!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF53645A), fontSize: 12),
          ),
        ],
      ],
    ),
  );
}

class AppStatusPill extends StatelessWidget {
  final String label;
  final AppStatusTone tone;

  const AppStatusPill({
    super.key,
    required this.label,
    this.tone = AppStatusTone.positive,
  });

  @override
  Widget build(BuildContext context) {
    final (backgroundColor, foregroundColor) = switch (tone) {
      AppStatusTone.positive => (
        const Color(0xFFE3F6EC),
        const Color(0xFF047857),
      ),
      AppStatusTone.warning => (
        const Color(0xFFFFF1D6),
        const Color(0xFF8A4B08),
      ),
      AppStatusTone.neutral => (
        const Color(0xFFEFF3F0),
        const Color(0xFF4F5F55),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foregroundColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
