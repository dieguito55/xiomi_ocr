import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/persona.dart';

class PersonaCard extends StatelessWidget {
  const PersonaCard({super.key, required this.persona, required this.onTap});

  final Persona persona;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final complete = persona.estaCompleto;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        border: Border.all(
          color: complete
              ? XiomiColors.success.withValues(alpha: 0.20)
              : XiomiColors.border.withValues(alpha: 0.5),
        ),
        boxShadow: XiomiColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(XiomiRadius.lg),
          onTap: onTap,
          splashColor: XiomiColors.primaryPurple.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // ── Avatar ─────────────────────────────
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: complete
                        ? XiomiColors.successLight
                        : XiomiColors.iceLilac,
                    borderRadius: BorderRadius.circular(XiomiRadius.md),
                  ),
                  child: Icon(
                    complete
                        ? Icons.check_circle_outline_rounded
                        : Icons.edit_note_rounded,
                    color: complete
                        ? XiomiColors.success
                        : XiomiColors.primaryPurple,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),

                // ── Info ───────────────────────────────
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        persona.nombreCompleto,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: XiomiColors.ink,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (persona.numero != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: XiomiColors.primaryPurple
                                    .withValues(alpha: 0.08),
                                borderRadius:
                                    BorderRadius.circular(6),
                              ),
                              child: Text(
                                '#${persona.numero}',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  color: XiomiColors.primaryPurple,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: Text(
                              persona.dni.isEmpty
                                  ? 'DNI pendiente'
                                  : 'DNI ${persona.dni}',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                color: XiomiColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // ── Status Badge ───────────────────────
                _StatusBadge(
                  text: complete ? 'Completo' : 'Pendiente',
                  complete: complete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.text, required this.complete});

  final String text;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: complete ? XiomiColors.successLight : XiomiColors.warningLight,
        borderRadius: BorderRadius.circular(XiomiRadius.pill),
        border: Border.all(
          color: complete
              ? XiomiColors.success.withValues(alpha: 0.25)
              : XiomiColors.warning.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Inter',
          color: complete ? XiomiColors.success : XiomiColors.warning,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
