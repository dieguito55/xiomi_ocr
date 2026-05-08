import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../database/database_service.dart';
import '../models/app_stats.dart';
import '../models/persona.dart';
import '../models/sede.dart';
import '../services/excel_export_service.dart';
import '../widgets/metric_card.dart';
import '../widgets/sede_switcher_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.sede,
    required this.onChangeSede,
    required this.onScanPressed,
  });

  final Sede sede;
  final VoidCallback onChangeSede;
  final VoidCallback onScanPressed;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sede.id != widget.sede.id) {
      _future = _load();
    }
  }

  Future<_HomeData> _load() async {
    final db = DatabaseService.instance;
    return _HomeData(
      stats: await db.stats(sedeId: widget.sede.id!),
      last: await db.lastPersona(sedeId: widget.sede.id!),
    );
  }

  Future<void> _export() async {
    final personas = await DatabaseService.instance.allPersonas(
      sedeId: widget.sede.id!,
    );
    if (!mounted) return;
    if (personas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Todavia no hay registros para exportar.'),
        ),
      );
      return;
    }
    final file = await ExcelExportService.instance.exportPadron(
      personas,
      sede: widget.sede,
    );
    await ExcelExportService.instance.share(file);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HomeData>(
      future: _future,
      builder: (context, snapshot) {
        final data =
            snapshot.data ??
            const _HomeData(
              stats: AppStats(
                total: 0,
                completos: 0,
                pendientes: 0,
                duplicados: 0,
                listosExportar: 0,
              ),
            );
        return RefreshIndicator(
          color: XiomiColors.primaryPurple,
          onRefresh: () async {
            setState(() {
              _future = _load();
            });
          },
          child: ListView(
            padding: XiomiSpacing.screenPadding,
            children: [
              // ── Header ─────────────────────────────
              _HomeHeader(
                sede: widget.sede,
                onChangeSede: widget.onChangeSede,
              ),
              const SizedBox(height: 20),

              // ── Active Sede Banner ─────────────────
              _ActiveSedeBanner(sede: widget.sede),
              const SizedBox(height: 20),

              // ── Section Title ──────────────────────
              const _SectionTitle(
                title: 'Resumen',
                icon: Icons.analytics_outlined,
              ),
              const SizedBox(height: 12),

              // ── Metrics Grid ───────────────────────
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.15,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  MetricCard(
                    title: 'Registros guardados',
                    value: data.stats.total,
                    icon: Icons.people_alt_rounded,
                    accent: XiomiColors.primaryPurple,
                  ),
                  MetricCard(
                    title: 'Completos',
                    value: data.stats.completos,
                    icon: Icons.verified_rounded,
                    accent: XiomiColors.success,
                  ),
                  MetricCard(
                    title: 'Pendientes',
                    value: data.stats.pendientes,
                    icon: Icons.pending_actions_rounded,
                    accent: XiomiColors.warning,
                  ),
                  MetricCard(
                    title: 'DNIs duplicados',
                    value: data.stats.duplicados,
                    icon: Icons.content_copy_rounded,
                    accent: XiomiColors.error,
                  ),
                  MetricCard(
                    title: 'Listos para exportar',
                    value: data.stats.listosExportar,
                    icon: Icons.table_chart_rounded,
                    accent: XiomiColors.aquaBlue,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Quick Actions Section ──────────────
              const _SectionTitle(
                title: 'Acciones rápidas',
                icon: Icons.bolt_rounded,
              ),
              const SizedBox(height: 12),

              // ── Primary CTA ────────────────────────
              _PrimaryActionButton(
                onPressed: widget.onScanPressed,
                icon: Icons.camera_alt_rounded,
                label: 'Escanear nuevo DNI',
                subtitle: 'Captura y extrae datos automáticamente',
              ),
              const SizedBox(height: 10),

              // ── Export Button ──────────────────────
              _SecondaryActionButton(
                onPressed: _export,
                icon: Icons.ios_share_rounded,
                label: 'Exportar padrón',
              ),
              const SizedBox(height: 24),

              // ── Last Record ────────────────────────
              if (data.last != null) ...[
                const _SectionTitle(
                  title: 'Último registro',
                  icon: Icons.history_rounded,
                ),
                const SizedBox(height: 12),
                _LastRecord(persona: data.last!),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  SECTION TITLE
// ─────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: XiomiColors.muted),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Inter',
            color: XiomiColors.muted,
            fontWeight: FontWeight.w600,
            fontSize: 13,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  HOME HEADER
// ─────────────────────────────────────────────────────────────

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.sede, required this.onChangeSede});

  final Sede sede;
  final VoidCallback onChangeSede;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: XiomiColors.heroGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.document_scanner_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Xiomi',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: XiomiColors.ink,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Panel de control de padrones',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: XiomiColors.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        SedeSwitcherButton(sede: sede, onPressed: onChangeSede),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  ACTIVE SEDE BANNER
// ─────────────────────────────────────────────────────────────

class _ActiveSedeBanner extends StatelessWidget {
  const _ActiveSedeBanner({required this.sede});

  final Sede sede;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            XiomiColors.primaryPurple.withValues(alpha: 0.08),
            XiomiColors.aquaBlue.withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        border: Border.all(
          color: XiomiColors.primaryPurple.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: XiomiColors.primaryPurple.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(XiomiRadius.sm),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: XiomiColors.primaryPurple,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sede activa',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: XiomiColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sede.displayName,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: XiomiColors.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: XiomiColors.success.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(XiomiRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: XiomiColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                const Text(
                  'Activa',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: XiomiColors.success,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  PRIMARY ACTION BUTTON
// ─────────────────────────────────────────────────────────────

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.subtitle,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: XiomiColors.heroGradient,
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        boxShadow: XiomiColors.buttonShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(XiomiRadius.lg),
          splashColor: Colors.white.withValues(alpha: 0.15),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(XiomiRadius.md),
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white.withValues(alpha: 0.7),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  SECONDARY ACTION BUTTON
// ─────────────────────────────────────────────────────────────

class _SecondaryActionButton extends StatelessWidget {
  const _SecondaryActionButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        border: Border.all(color: XiomiColors.border),
        boxShadow: XiomiColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(XiomiRadius.lg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: XiomiColors.primaryPurple, size: 20),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: XiomiColors.primaryPurple,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  LAST RECORD
// ─────────────────────────────────────────────────────────────

class _LastRecord extends StatelessWidget {
  const _LastRecord({required this.persona});

  final Persona persona;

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
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: XiomiColors.iceLilac,
              borderRadius: BorderRadius.circular(XiomiRadius.md),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: XiomiColors.primaryPurple,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${persona.numero ?? '-'}  ${persona.nombreCompleto}',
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
                Text(
                  persona.dni.isEmpty ? 'DNI pendiente' : 'DNI ${persona.dni}',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: XiomiColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: XiomiColors.mutedLight,
            size: 20,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  HOME DATA MODEL
// ─────────────────────────────────────────────────────────────

class _HomeData {
  const _HomeData({required this.stats, this.last});

  final AppStats stats;
  final Persona? last;
}
