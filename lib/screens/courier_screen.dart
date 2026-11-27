import 'package:flutter/material.dart';
import '../services/bake_store.dart';
import '../theme/bake_theme.dart';
import '../widgets/interactive_media.dart';

class CourierScreen extends StatefulWidget {
  final BakeStore store;
  const CourierScreen({super.key, required this.store});

  @override
  State<CourierScreen> createState() => _CourierScreenState();
}

class _CourierScreenState extends State<CourierScreen> {
  String _tab = 'Zonas y Pedidos';
  final _pinCtrl = TextEditingController();

  bool _docIdentidadOk = true;
  bool _licenciaOk = true;
  bool _soatOk = true;
  bool _tarjetaPropiedadOk = true;

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  bool get _documentsCompleted =>
      _docIdentidadOk && _licenciaOk && _soatOk && _tarjetaPropiedadOk;

  void _openDocumentsFormDialog({VoidCallback? onCompleted}) {
    bool d1 = _docIdentidadOk;
    bool d2 = _licenciaOk;
    bool d3 = _soatOk;
    bool d4 = _tarjetaPropiedadOk;

    showDialog(
      context: context,
      builder: (ctx) => BlurredModalBackdrop(
        child: StatefulBuilder(
          builder: (ctx, setModal) => AlertDialog(
            backgroundColor: BakeColors.cremaTarjeta,
            title: const Text('Formulario de documentos del repartidor'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _yesNoRow('Documento de identidad al día', d1, (v) => setModal(() => d1 = v)),
                  _yesNoRow('Licencia de conducción vigente', d2, (v) => setModal(() => d2 = v)),
                  _yesNoRow('SOAT vigente', d3, (v) => setModal(() => d3 = v)),
                  _yesNoRow('Tarjeta de propiedad en regla', d4, (v) => setModal(() => d4 = v)),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: BakeColors.caramelo, foregroundColor: Colors.white),
                onPressed: () {
                  setState(() {
                    _docIdentidadOk = d1;
                    _licenciaOk = d2;
                    _soatOk = d3;
                    _tarjetaPropiedadOk = d4;
                  });
                  Navigator.pop(ctx);
                  if (_documentsCompleted) {
                    onCompleted?.call();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Debes responder Sí en todos los documentos para aceptar pedidos.')),
                    );
                  }
                },
                child: const Text('Guardar formulario'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _yesNoRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          ChoiceChip(label: const Text('Sí'), selected: value, onSelected: (_) => onChanged(true)),
          const SizedBox(width: 6),
          ChoiceChip(label: const Text('No'), selected: !value, onSelected: (_) => onChanged(false)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final courierName = store.currentUser?.nombre ?? 'Mateo Rojas';

    return Scaffold(
      appBar: AppBar(title: const Text('Panel Repartidor — BAKE GO')),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 200,
            color: BakeColors.barraLateral,
            child: ListView(
              children: ['Zonas y Pedidos', 'Documentos', 'Perfil', 'Ajustes', 'Historial']
                  .map((t) => ListTile(
                        title: Text(t, style: TextStyle(color: _tab == t ? BakeColors.trigoDorado : Colors.white, fontSize: 13)),
                        onTap: () => setState(() => _tab = t),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_tab, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (_tab == 'Zonas y Pedidos') ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: BakeColors.arenaSuave, borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Mapa de Zonas — Mejores Tarifas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 6),
                          ...store.bakeries.map((b) => Text('• ${b.nombre} (${b.direccion}): multiplicador ${b.zonaTarifaMultiplicador}x')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (store.orders.isEmpty)
                      const Text('No hay pedidos activos por el momento.')
                    else
                      ...store.orders.map((o) {
                        return Card(
                          color: BakeColors.cremaTarjeta,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Pedido #${o.id} • ${o.panaderiaNombre} → ${o.direccionEntrega}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text('Estado: ${o.stage.name} ${o.cancelado ? "(CANCELADO: ${o.motivoMulta})" : ""}'),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    ElevatedButton(
                                      onPressed: () {
                                        void acceptNow() {
                                          final err = store.assignCourierToOrder(o.id, courierName);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(err ?? 'Pedido #${o.id} aceptado (máx. 3 cercanos).')),
                                          );
                                          setState(() {});
                                        }

                                        if (!_documentsCompleted) {
                                          _openDocumentsFormDialog(onCompleted: acceptNow);
                                        } else {
                                          acceptNow();
                                        }
                                      },
                                      child: const Text('Aceptar'),
                                    ),
                                    OutlinedButton(
                                      onPressed: () {
                                        final msg = store.cancelOrderWithRule(o.id, porRepartidor: true);
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                                        setState(() {});
                                      },
                                      child: const Text('Cancelar (regla 2 min)'),
                                    ),
                                  ],
                                ),
                                if (!o.cancelado) ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 140,
                                        child: TextField(
                                          controller: _pinCtrl,
                                          decoration: const InputDecoration(isDense: true, labelText: 'PIN del cliente'),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: BakeColors.exito, foregroundColor: Colors.white),
                                        onPressed: () {
                                          final ok = store.completeDeliveryWithPin(o.id, _pinCtrl.text);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(ok ? 'Entrega confirmada con PIN.' : 'PIN incorrecto.')),
                                          );
                                          setState(() {});
                                        },
                                        child: const Text('Confirmar entrega'),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                  if (_tab == 'Documentos') ...[
                    Card(
                      color: BakeColors.cremaTarjeta,
                      child: ListTile(
                        title: Text(_documentsCompleted ? 'Formulario completo (listo para aceptar pedidos)' : 'Formulario pendiente'),
                        subtitle: const Text('Completa las opciones Sí / No de tus documentos antes de aceptar pedidos.'),
                        trailing: ElevatedButton(
                          onPressed: () => _openDocumentsFormDialog(),
                          child: const Text('Llenar formulario'),
                        ),
                      ),
                    ),
                  ],
                  if (_tab == 'Perfil' || _tab == 'Ajustes' || _tab == 'Historial')
                    const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Sección de repartidor: Perfil, Ajustes e Historial de entregas.'))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}