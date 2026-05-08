import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../database/database_service.dart';
import '../models/persona.dart';
import '../models/sede.dart';
import '../services/excel_export_service.dart';
import '../widgets/persona_card.dart';
import '../widgets/sede_switcher_button.dart';
import 'review_screen.dart';

class DataScreen extends StatefulWidget {
  const DataScreen({super.key, required this.sede, required this.onChangeSede});

  final Sede sede;
  final VoidCallback onChangeSede;

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  final _searchController = TextEditingController();
  late Future<List<Persona>> _future;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _future = _searchFuture();
    _searchController.addListener(_search);
  }

  @override
  void didUpdateWidget(covariant DataScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sede.id != widget.sede.id) {
      _search();
    }
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_search)
      ..dispose();
    super.dispose();
  }

  Future<List<Persona>> _searchFuture() {
    return DatabaseService.instance.searchPersonas(
      _searchController.text,
      sedeId: widget.sede.id!,
    );
  }

  void _search() {
    setState(() {
      _future = _searchFuture();
    });
  }

  Future<void> _open(Persona persona) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ReviewScreen(persona: persona, sede: widget.sede),
      ),
    );
    if (changed == true) _search();
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      final personas = await DatabaseService.instance.allPersonas(
        sedeId: widget.sede.id!,
      );
      if (!mounted) return;
      if (personas.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No hay registros para exportar.')),
        );
        return;
      }
      final file = await ExcelExportService.instance.exportPadron(
        personas,
        sede: widget.sede,
      );
      await ExcelExportService.instance.share(file);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo exportar: $error')));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ───────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                                color: XiomiColors.aquaBlue
                                    .withValues(alpha: 0.12),
                                borderRadius:
                                    BorderRadius.circular(XiomiRadius.sm),
                              ),
                              child: const Icon(
                                Icons.folder_rounded,
                                color: XiomiColors.aquaBlue,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Datos',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: XiomiColors.ink,
                                    letterSpacing: -0.5,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Registros de ${widget.sede.displayName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            color: XiomiColors.muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SedeSwitcherButton(
                    sede: widget.sede,
                    onPressed: widget.onChangeSede,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Search Bar ─────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(XiomiRadius.md),
                  boxShadow: XiomiColors.cardShadow,
                ),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: XiomiColors.mutedLight,
                    ),
                    hintText: 'Buscar por DNI, nombres, apellidos...',
                    hintStyle: const TextStyle(
                      fontFamily: 'Inter',
                      color: XiomiColors.mutedLight,
                      fontWeight: FontWeight.w400,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(XiomiRadius.md),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(XiomiRadius.md),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(XiomiRadius.md),
                      borderSide: const BorderSide(
                        color: XiomiColors.primaryPurple,
                        width: 1.5,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ── Export Button ──────────────────────
              _ExportButton(
                exporting: _exporting,
                onPressed: _exporting ? null : _export,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),

        // ── List ─────────────────────────────────────
        Expanded(
          child: FutureBuilder<List<Persona>>(
            future: _future,
            builder: (context, snapshot) {
              final personas = snapshot.data ?? const <Persona>[];
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: XiomiColors.primaryPurple,
                  ),
                );
              }
              if (personas.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: XiomiColors.iceLilac,
                            borderRadius:
                                BorderRadius.circular(XiomiRadius.lg),
                          ),
                          child: const Icon(
                            Icons.inbox_rounded,
                            color: XiomiColors.primaryPurple,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Sin registros',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: XiomiColors.ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'No hay registros guardados en esta sede.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: XiomiColors.muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                color: XiomiColors.primaryPurple,
                onRefresh: () async => _search(),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                  itemCount: personas.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final persona = personas[index];
                    return PersonaCard(
                      persona: persona,
                      onTap: () => _open(persona),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  EXPORT BUTTON
// ─────────────────────────────────────────────────────────────

class _ExportButton extends StatelessWidget {
  const _ExportButton({required this.exporting, required this.onPressed});

  final bool exporting;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(XiomiRadius.md),
        border: Border.all(color: XiomiColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(XiomiRadius.md),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(XiomiRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (exporting)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: XiomiColors.primaryPurple,
                    ),
                  )
                else
                  const Icon(
                    Icons.table_chart_rounded,
                    size: 18,
                    color: XiomiColors.primaryPurple,
                  ),
                const SizedBox(width: 10),
                Text(
                  exporting ? 'Exportando...' : 'Exportar esta sede',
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
