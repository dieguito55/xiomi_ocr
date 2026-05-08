import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.accent = XiomiColors.aquaBlue,
  });

  final String title;
  final int value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        border: Border.all(color: XiomiColors.border.withValues(alpha: 0.5)),
        boxShadow: XiomiColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ── Icon Container ───────────────────────
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(XiomiRadius.sm),
            ),
            child: Icon(icon, size: 20, color: accent),
          ),
          const Spacer(),

          // ── Value ────────────────────────────────
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: XiomiColors.ink,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),

          // ── Title ────────────────────────────────
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: XiomiColors.muted,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
