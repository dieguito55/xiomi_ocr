import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../database/database_service.dart';
import '../models/sede.dart';

class SedeSelectionScreen extends StatefulWidget {
  const SedeSelectionScreen({
    super.key,
    this.pickMode = false,
    this.currentSedeId,
    this.onSelected,
  });

  final bool pickMode;
  final int? currentSedeId;
  final void Function(BuildContext context, Sede sede)? onSelected;

  @override
  State<SedeSelectionScreen> createState() => _SedeSelectionScreenState();
}

class _SedeSelectionScreenState extends State<SedeSelectionScreen> {
  List<Sede> _sedes = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSedes();
  }

  Future<void> _loadSedes() async {
    setState(() => _loading = true);
    final sedes = await DatabaseService.instance.allSedes();
    if (!mounted) return;
    setState(() {
      _sedes = sedes;
      _loading = false;
    });
  }

  void _enter(Sede sede) {
    if (widget.pickMode) {
      Navigator.of(context).pop(sede);
      return;
    }
    widget.onSelected?.call(context, sede);
  }

  Future<void> _saveSede([Sede? sede]) async {
    try {
      final result = await Navigator.of(context).push<Sede>(
        MaterialPageRoute(builder: (_) => _SedeFormPage(sede: sede)),
      );
      if (result == null) return;
      final saved = await DatabaseService.instance.saveSede(result);
      if (!mounted) return;
      final fresh = await DatabaseService.instance.allSedes();
      if (!mounted) return;
      setState(() {
        _sedes = fresh;
        _loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            sede == null ? 'Sede creada correctamente.' : 'Sede actualizada.',
          ),
        ),
      );
      if (sede == null) _enter(saved);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo guardar: $error')));
    }
  }

  Future<void> _deleteSede(Sede sede) async {
    if (sede.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar sede'),
        content: Text(
          'Se eliminara "${sede.displayName}" y todos sus registros locales. Esta accion no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await DatabaseService.instance.deleteSede(sede.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sede eliminada correctamente.')),
      );
      if (widget.pickMode && sede.id == widget.currentSedeId) {
        Navigator.of(context).pop();
        return;
      }
      final fresh = await DatabaseService.instance.allSedes();
      if (!mounted) return;
      setState(() {
        _sedes = fresh;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo eliminar: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: XiomiColors.coldWhite,
      body: SafeArea(
        child: RefreshIndicator(
          color: XiomiColors.primaryPurple,
          onRefresh: _loadSedes,
          child: ListView(
            padding: XiomiSpacing.screenPadding,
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
                            if (!widget.pickMode) ...[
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
                            ],
                            Text(
                              widget.pickMode ? 'Cambiar sede' : 'Xiomi',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: XiomiColors.ink,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.pickMode
                              ? 'Elige el sector estadístico activo'
                              : 'Selecciona la sede antes de escanear',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            color: XiomiColors.muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: XiomiColors.heroGradient,
                      borderRadius: BorderRadius.circular(XiomiRadius.md),
                      boxShadow: XiomiColors.buttonShadow,
                    ),
                    child: IconButton(
                      tooltip: 'Agregar sede',
                      onPressed: () => _saveSede(),
                      icon: const Icon(Icons.add_rounded, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SedeHeroCard(count: _sedes.length),
              const SizedBox(height: 20),
              if (_loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(
                      color: XiomiColors.primaryPurple,
                    ),
                  ),
                )
              else if (_sedes.isEmpty)
                _EmptySedes(onCreate: () => _saveSede())
              else ...[
                for (final sede in _sedes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _SedeCard(
                      sede: sede,
                      selected: sede.id == widget.currentSedeId,
                      onEnter: () => _enter(sede),
                      onEdit: () => _saveSede(sede),
                      onDelete: () => _deleteSede(sede),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SedeHeroCard extends StatelessWidget {
  const _SedeHeroCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: XiomiColors.heroGradient,
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        boxShadow: XiomiColors.buttonShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(XiomiRadius.md),
            ),
            child: const Icon(Icons.map_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Padrones separados',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count sedes registradas. Cada sede tiene numeración y Excel propios.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: Colors.white.withValues(alpha: 0.80),
                    fontSize: 12,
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

class _EmptySedes extends StatelessWidget {
  const _EmptySedes({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        border: Border.all(color: XiomiColors.border.withValues(alpha: 0.5)),
        boxShadow: XiomiColors.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: XiomiColors.iceLilac,
              borderRadius: BorderRadius.circular(XiomiRadius.lg),
            ),
            child: const Icon(
              Icons.add_location_alt_rounded,
              size: 28,
              color: XiomiColors.primaryPurple,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Crea tu primera sede',
            style: TextStyle(
              fontFamily: 'Inter',
              color: XiomiColors.ink,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Todo lo que escanees se guardará dentro de la sede activa.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              color: XiomiColors.muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Agregar sede'),
          ),
        ],
      ),
    );
  }
}

class _SedeCard extends StatelessWidget {
  const _SedeCard({
    required this.sede,
    required this.selected,
    required this.onEnter,
    required this.onEdit,
    required this.onDelete,
  });

  final Sede sede;
  final bool selected;
  final VoidCallback onEnter;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        border: Border.all(
          color: selected
              ? XiomiColors.primaryPurple.withValues(alpha: 0.4)
              : XiomiColors.border.withValues(alpha: 0.5),
          width: selected ? 1.5 : 1,
        ),
        boxShadow: XiomiColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(XiomiRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(XiomiRadius.lg),
          onTap: onEnter,
          splashColor: XiomiColors.primaryPurple.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: selected
                        ? XiomiColors.primaryPurple
                        : XiomiColors.iceLilac,
                    borderRadius: BorderRadius.circular(XiomiRadius.md),
                  ),
                  child: Icon(
                    selected ? Icons.check_rounded : Icons.location_city_rounded,
                    color: selected ? Colors.white : XiomiColors.primaryPurple,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sede.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: XiomiColors.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        sede.descripcion.isEmpty
                            ? 'Sector estadístico'
                            : sede.descripcion,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: XiomiColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: XiomiColors.primaryPurple.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(XiomiRadius.sm),
                      ),
                      child: IconButton(
                        tooltip: 'Entrar',
                        onPressed: onEnter,
                        icon: const Icon(
                          Icons.login_rounded,
                          color: XiomiColors.primaryPurple,
                          size: 20,
                        ),
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        padding: const EdgeInsets.all(8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Editar',
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_rounded, size: 18),
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          padding: const EdgeInsets.all(6),
                        ),
                        IconButton(
                          tooltip: 'Eliminar',
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: XiomiColors.error),
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          padding: const EdgeInsets.all(6),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SedeFormPage extends StatefulWidget {
  const _SedeFormPage({this.sede});

  final Sede? sede;

  @override
  State<_SedeFormPage> createState() => _SedeFormPageState();
}

class _SedeFormPageState extends State<_SedeFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _codigo;
  late final TextEditingController _descripcion;

  @override
  void initState() {
    super.initState();
    final sede = widget.sede;
    _nombre = TextEditingController(text: sede?.nombre ?? '');
    _codigo = TextEditingController(text: sede?.codigo ?? '');
    _descripcion = TextEditingController(text: sede?.descripcion ?? '');
  }

  @override
  void dispose() {
    _nombre.dispose();
    _codigo.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final base = widget.sede;
    Navigator.of(context).pop(
      Sede(
        id: base?.id,
        nombre: _nombre.text.trim(),
        codigo: _codigo.text.trim(),
        descripcion: _descripcion.text.trim(),
        fechaCreacion: base?.fechaCreacion ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.sede == null ? 'Nueva sede' : 'Editar sede',
          style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: XiomiColors.primaryPurple.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(XiomiRadius.lg),
                border: Border.all(
                  color: XiomiColors.primaryPurple.withValues(alpha: 0.12),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: XiomiColors.primaryPurple.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(XiomiRadius.sm),
                    ),
                    child: Icon(
                      widget.sede == null
                          ? Icons.add_business_rounded
                          : Icons.edit_location_alt_rounded,
                      color: XiomiColors.primaryPurple,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Define el sector estadístico donde se guardarán los escaneos.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: XiomiColors.ink,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.edit_note_rounded, size: 18, color: XiomiColors.muted),
                const SizedBox(width: 8),
                Text(
                  'Datos de sede',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontFamily: 'Inter',
                    color: XiomiColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w500),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.location_city_rounded),
                labelText: 'Nombre de sede o sector',
              ),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Escribe el nombre de la sede.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _codigo,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w500),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.tag_rounded),
                labelText: 'Código corto',
                hintText: 'Ej. SECTOR-01',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descripcion,
              maxLines: 2,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w500),
              decoration: const InputDecoration(
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: Icon(Icons.notes_rounded),
                ),
                labelText: 'Descripción',
              ),
            ),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                gradient: XiomiColors.heroGradient,
                borderRadius: BorderRadius.circular(XiomiRadius.md),
                boxShadow: XiomiColors.buttonShadow,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(XiomiRadius.md),
                child: InkWell(
                  onTap: _submit,
                  borderRadius: BorderRadius.circular(XiomiRadius.md),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.save_rounded, color: Colors.white, size: 20),
                        SizedBox(width: 10),
                        Text(
                          'Guardar sede',
                          style: TextStyle(
                            fontFamily: 'Inter', color: Colors.white,
                            fontWeight: FontWeight.w600, fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
              label: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
