import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/sede.dart';

class SedeSwitcherButton extends StatelessWidget {
  const SedeSwitcherButton({
    super.key,
    required this.sede,
    required this.onPressed,
  });

  final Sede sede;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Cambiar sede',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(XiomiRadius.md),
          onTap: onPressed,
          splashColor: XiomiColors.primaryPurple.withValues(alpha: 0.08),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(XiomiRadius.md),
              border: Border.all(
                color: XiomiColors.border,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: XiomiColors.primaryPurple.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.location_city_rounded,
                    size: 14,
                    color: XiomiColors.primaryPurple,
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Text(
                    sede.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: XiomiColors.ink,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.unfold_more_rounded,
                  size: 16,
                  color: XiomiColors.mutedLight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
