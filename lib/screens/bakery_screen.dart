import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/bake_store.dart';
import '../theme/bake_theme.dart';
import '../widgets/interactive_media.dart';

class BakeryScreen extends StatefulWidget {
  final BakeStore store;
  const BakeryScreen({super.key, required this.store});

  @override
  State<BakeryScreen> createState() => _BakeryScreenState();
}

class _BakeryScreenState extends State<BakeryScreen> {
  String _tab = 'Inventario';
  String _search = '';
// funcionamiento de su papa
  static const List<MapEntry<String, String>> _ingredientImageChoices = [
    MapEntry('Harina de trigo (assets/harina.jpg)', 'assets/harina.jpg'),
    MapEntry('Mantequilla (assets/mantequilla.jpg)', 'assets/mantequilla.jpg'),
    MapEntry('Levadura / Masa madre (assets/levadura.jpg)', 'assets/levadura.jpg'),
    MapEntry('Dulces / Repostería (assets/tarta_frutos_rojos.jpg)', 'assets/tarta_frutos_rojos.jpg'),
    MapEntry('Canela / Especias (assets/rollos_canela.jpg)', 'assets/rollos_canela.jpg'),
    MapEntry('Horno / Panadería (assets/panes1.jpg)', 'assets/panes1.jpg'),
  ];

  final Map<String, String> _customIngredientAssets = {};

  String _resolveIngredientAsset(String name) {
    final custom = _customIngredientAssets[name.trim().toLowerCase()];
    if (custom != null && custom.isNotEmpty) return custom;

    final lower = name.toLowerCase();
    if (lower.contains('harina')) return 'assets/harina.jpg';
    if (lower.contains('mantequilla')) return 'assets/mantequilla.jpg';
    if (lower.contains('levadura') || lower.contains('masa')) return 'assets/levadura.jpg';
    if (lower.contains('azúcar') || lower.contains('azucar') || lower.contains('fruta') || lower.contains('crema')) {
      return 'assets/tarta_frutos_rojos.jpg';
    }
    if (lower.contains('canela') || lower.contains('esencia') || lower.contains('chocolate')) {
      return 'assets/rollos_canela.jpg';
    }
    return 'assets/panes1.jpg';
  }

  void _openAddIngredientDialog() {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '10');
    final minCtrl = TextEditingController(text: '3');
    String selectedAsset = 'assets/pan.jpg';

    showDialog(
      context: context,
      builder: (ctx) => BlurredModalBackdrop(
        child: StatefulBuilder(
          builder: (ctx, setModal) => AlertDialog(
            backgroundColor: BakeColors.cremaTarjeta,
            title: const Text('Agregar insumo de preparación'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nombre del insumo'),
                    onChanged: (val) {
                      if (val.trim().isNotEmpty) {
                        setModal(() => selectedAsset = _resolveIngredientAsset(val));
                      }
                    },
                  ),
                  TextField(controller: qtyCtrl, decoration: const InputDecoration(labelText: 'Cantidad actual (kg)')),
                  TextField(controller: minCtrl, decoration: const InputDecoration(labelText: 'Mínimo alerta (kg)')),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedAsset,
                    decoration: const InputDecoration(labelText: 'Imagen del insumo'),
                    items: _ingredientImageChoices
                        .map((e) => DropdownMenuItem(value: e.value, child: Text(e.key, style: const TextStyle(fontSize: 12))))
                        .toList(),
                    onChanged: (v) => setModal(() => selectedAsset = v ?? 'assets/pan.jpg'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: BakeColors.caramelo, foregroundColor: Colors.white),
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                  final minQty = double.tryParse(minCtrl.text.trim()) ?? 0;
                  if (name.isNotEmpty) {
                    setState(() {
                      _customIngredientAssets[name.toLowerCase()] = selectedAsset;
                      widget.store.ingredientes.add(
                        IngredientStock(
                          nombre: name,
                          cantidadActualKg: qty,
                          minimoAlertaKg: minQty,
                        ),
                      );
                    });
                    widget.store.checkIngredientsAndNotify();
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Agregar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openEditIngredientDialog(IngredientStock ing) {
    final nameCtrl = TextEditingController(text: ing.nombre);
    final qtyCtrl = TextEditingController(text: ing.cantidadActualKg.toString());
    final minCtrl = TextEditingController(text: ing.minimoAlertaKg.toString());
    String selectedAsset = _resolveIngredientAsset(ing.nombre);

    showDialog(
      context: context,
      builder: (ctx) => BlurredModalBackdrop(
        child: StatefulBuilder(
          builder: (ctx, setModal) => AlertDialog(
            backgroundColor: BakeColors.cremaTarjeta,
            title: const Text('Editar insumo de preparación'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Insumo')),
                  TextField(controller: qtyCtrl, decoration: const InputDecoration(labelText: 'Cantidad actual (kg)')),
                  TextField(controller: minCtrl, decoration: const InputDecoration(labelText: 'Mínimo alerta (kg)')),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _ingredientImageChoices.any((e) => e.value == selectedAsset)
                        ? selectedAsset
                        : 'assets/panes1.jpg',
                    decoration: const InputDecoration(labelText: 'Imagen del insumo'),
                    items: _ingredientImageChoices
                        .map((e) => DropdownMenuItem(value: e.value, child: Text(e.key, style: const TextStyle(fontSize: 12))))
                        .toList(),
                    onChanged: (v) => setModal(() => selectedAsset = v ?? 'assets/panes1.jpg'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: BakeColors.caramelo, foregroundColor: Colors.white),
                onPressed: () {
                  final newName = nameCtrl.text.trim().isNotEmpty ? nameCtrl.text.trim() : ing.nombre;
                  final qty = double.tryParse(qtyCtrl.text.trim()) ?? ing.cantidadActualKg;
                  final minQty = double.tryParse(minCtrl.text.trim()) ?? ing.minimoAlertaKg;
                  final idx = widget.store.ingredientes.indexOf(ing);

                  setState(() {
                    _customIngredientAssets.remove(ing.nombre.toLowerCase());
                    _customIngredientAssets[newName.toLowerCase()] = selectedAsset;
                    if (idx >= 0) {
                      widget.store.ingredientes[idx] = IngredientStock(
                        nombre: newName,
                        cantidadActualKg: qty,
                        minimoAlertaKg: minQty,
                      );
                    } else {
                      ing.cantidadActualKg = qty;
                      ing.minimoAlertaKg = minQty;
                    }
                  });

                  widget.store.checkIngredientsAndNotify();
                  Navigator.pop(ctx);
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openEditBakeryProfileDialog() {
    final user = widget.store.currentUser;
    final bakeryNameCtrl = TextEditingController(text: user?.nombrePanaderia ?? 'Horno de la Abuela');
    final ownerNameCtrl = TextEditingController(text: user?.nombre ?? 'Carlos Ruiz');
    final cityCtrl = TextEditingController(text: user?.ciudad ?? 'Bogotá');
    final phoneCtrl = TextEditingController(text: user?.telefono ?? '+57 311 222 3344');

    showDialog(
      context: context,
      builder: (ctx) => BlurredModalBackdrop(
        child: AlertDialog(
          backgroundColor: BakeColors.cremaTarjeta,
          title: const Text('Editar perfil de panadería'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: bakeryNameCtrl, decoration: const InputDecoration(labelText: 'Nombre de la panadería')),
              TextField(controller: ownerNameCtrl, decoration: const InputDecoration(labelText: 'Encargado')),
              TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'Ciudad')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Teléfono')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: BakeColors.caramelo, foregroundColor: Colors.white),
              onPressed: () {
                setState(() {
                  if (user != null) {
                    final idx = widget.store.registeredUsers.indexWhere((u) => u.id == user.id);
                    if (idx >= 0) {
                      final old = widget.store.registeredUsers[idx];
                      final updated = RegisteredUser(
                        id: old.id,
                        role: old.role,
                        nombre: ownerNameCtrl.text.trim().isEmpty ? old.nombre : ownerNameCtrl.text.trim(),
                        email: old.email,
                        password: old.password,
                        telefono: phoneCtrl.text.trim().isEmpty ? old.telefono : phoneCtrl.text.trim(),
                        ciudad: cityCtrl.text.trim().isEmpty ? old.ciudad : cityCtrl.text.trim(),
                        nombrePanaderia: bakeryNameCtrl.text.trim().isEmpty
                            ? old.nombrePanaderia
                            : bakeryNameCtrl.text.trim(),
                        tipoVehiculo: old.tipoVehiculo,
                        placa: old.placa,
                        colorVehiculo: old.colorVehiculo,
                        modeloVehiculo: old.modeloVehiculo,
                        fotoPerfilPng: old.fotoPerfilPng,
                        documentoPng: old.documentoPng,
                        licenciaPng: old.licenciaPng,
                        soatPng: old.soatPng,
                        tarjetaPropiedadPng: old.tarjetaPropiedadPng,
                        aceptoTerminos: old.aceptoTerminos,
                        activo: old.activo,
                        fechaRegistro: old.fechaRegistro,
                      );
                      widget.store.registeredUsers[idx] = updated;
                      widget.store.currentUser = updated;
                    }
                  }
                });
                Navigator.pop(ctx);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddProductDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '20');
    String statusChoice = 'Disponible';
    String? optionalTag;

    showDialog(
      context: context,
      builder: (ctx) => BlurredModalBackdrop(
        child: StatefulBuilder(
          builder: (ctx, setModal) => AlertDialog(
            backgroundColor: BakeColors.cremaTarjeta,
            title: const Text('Agregar nuevo producto'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre del producto')),
                  TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Precio (COP)')),
                  TextField(controller: stockCtrl, decoration: const InputDecoration(labelText: 'Stock (unidades)')),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: statusChoice,
                    decoration: const InputDecoration(labelText: 'Estado'),
                    items: const [
                      DropdownMenuItem(value: 'Disponible', child: Text('Disponible')),
                      DropdownMenuItem(value: 'Agotado', child: Text('Agotado')),
                      DropdownMenuItem(value: 'Sin reponer', child: Text('Sin reponer')),
                    ],
                    onChanged: (v) => setModal(() => statusChoice = v ?? 'Disponible'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String?>(
                    initialValue: optionalTag,
                    decoration: const InputDecoration(labelText: 'Etiqueta especial (opcional)'),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Ninguna (opcional)')),
                      DropdownMenuItem(value: 'Favorito', child: Text('Favorito')),
                      DropdownMenuItem(value: 'Descuento', child: Text('Descuento')),
                      DropdownMenuItem(value: 'Promoción', child: Text('Promoción')),
                      DropdownMenuItem(value: 'Promociones por temporada', child: Text('Promociones por temporada')),
                      DropdownMenuItem(value: 'Ofertas especiales', child: Text('Ofertas especiales')),
                      DropdownMenuItem(value: 'Fechas especiales', child: Text('Fechas especiales')),
                    ],
                    onChanged: (v) => setModal(() => optionalTag = v),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: BakeColors.caramelo, foregroundColor: Colors.white),
                onPressed: () {
                  final price = int.tryParse(priceCtrl.text.trim());
                  final parsedStock = int.tryParse(stockCtrl.text.trim()) ?? 0;
                  if (nameCtrl.text.trim().isNotEmpty && price != null) {
                    final finalStock = statusChoice == 'Agotado' ? 0 : parsedStock;
                    setState(() {
                      widget.store.products.add(
                        ProductItem(
                          id: 'p-${DateTime.now().millisecondsSinceEpoch}',
                          nombre: nameCtrl.text.trim(),
                          panaderia: widget.store.currentUser?.nombrePanaderia ?? 'Horno de la Abuela',
                          categoria: 'Panes',
                          etiquetaEspecial: optionalTag ?? '',
                          precioCop: price,
                          stock: finalStock,
                          sinReponer: statusChoice == 'Sin reponer',
                          esFavorito: optionalTag == 'Favorito',
                          assetImage: 'assets/croissant.jpg',
                        ),
                      );
                    });
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickTile(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 105,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: BakeColors.cremaFondo, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Icon(icon, color: BakeColors.espresso),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final filteredIngredients = store.ingredientes
        .where((i) => i.nombre.toLowerCase().contains(_search.toLowerCase()))
        .toList();
    final filteredProds = store.products
        .where((p) => p.nombre.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    final bakeryTitle = store.currentUser?.nombrePanaderia ?? 'Horno de la Abuela';
    final ownerName = store.currentUser?.nombre ?? 'Carlos Ruiz';
    final cityName = store.currentUser?.ciudad ?? 'Bogotá';
    final avatarAsset = store.currentUser?.fotoPerfilPng ?? 'assets/logo_trigo.png';

    return Scaffold(
      appBar: AppBar(title: const Text('Panadería — BAKE GO')),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 200,
            color: BakeColors.barraLateral,
            child: ListView(
              children: ['Inventario', 'Mis productos', 'Reportes', 'Pedidos', 'Estado de entrega', 'Clientes', 'Perfil', 'Ajustes', 'Historial']
                  .map((t) => ListTile(
                        dense: true,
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
                  Text(_tab, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  if (_tab == 'Inventario') ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Insumos de preparación (harina, mantequilla, levadura y más)',
                            style: TextStyle(color: BakeColors.textoSecundario),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: BakeColors.caramelo, foregroundColor: Colors.white),
                          onPressed: _openAddIngredientDialog,
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Agregar insumo'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...filteredIngredients.map(
                      (ing) => Card(
                        color: BakeColors.cremaTarjeta,
                        child: ListTile(
                          leading: TapScaleImage(
                            assetPath: _resolveIngredientAsset(ing.nombre),
                            width: 56,
                            height: 56,
                          ),
                          title: Text(ing.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text.rich(
                            TextSpan(
                              style: const TextStyle(color: BakeColors.textoSecundario),
                              children: [
                                TextSpan(text: 'Disponible: ${ing.cantidadActualKg} kg • Mínimo alerta: ${ing.minimoAlertaKg} kg'),
                                if (ing.estaAgotado)
                                  const TextSpan(
                                    text: ' • ALERTA DE INSUMO',
                                    style: TextStyle(color: BakeColors.alerta, fontWeight: FontWeight.bold),
                                  ),
                              ],
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _openEditIngredientDialog(ing),
                                icon: const Icon(Icons.edit, size: 16),
                                label: const Text('Editar'),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                tooltip: 'Eliminar insumo',
                                icon: const Icon(Icons.delete_outline, color: BakeColors.alerta),
                                onPressed: () => setState(() {
                                  _customIngredientAssets.remove(ing.nombre.toLowerCase());
                                  store.ingredientes.remove(ing);
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],

                  if (_tab == 'Mis productos') ...[
                    Card(
                      color: BakeColors.cremaTarjeta,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                SizedBox(
                                  width: 220,
                                  child: TextField(
                                    onChanged: (v) => setState(() => _search = v),
                                    decoration: const InputDecoration(isDense: true, hintText: 'Buscar producto...', prefixIcon: Icon(Icons.search)),
                                  ),
                                ),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(backgroundColor: BakeColors.espresso, foregroundColor: Colors.white),
                                  onPressed: _openAddProductDialog,
                                  icon: const Icon(Icons.add, size: 16),
                                  label: const Text('Nuevo'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                columns: const [
                                  DataColumn(label: Text('Producto')),
                                  DataColumn(label: Text('Stock')),
                                  DataColumn(label: Text('Estado')),
                                  DataColumn(label: Text('Precio')),
                                  DataColumn(label: Text('Acciones')),
                                ],
                                rows: filteredProds.map((p) {
                                  final estado = p.stock == 0
                                      ? 'Agotado'
                                      : p.sinReponer
                                          ? 'Sin reponer'
                                          : 'Disponible';
                                  final colorEstado = p.stock == 0
                                      ? BakeColors.alerta
                                      : p.sinReponer
                                          ? BakeColors.caramelo
                                          : BakeColors.exito;
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            TapScaleImage(
                                              assetPath: p.assetImage,
                                              width: 38,
                                              height: 38,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            const SizedBox(width: 10),
                                            Text(p.nombre),
                                          ],
                                        ),
                                      ),
                                      DataCell(Text('${p.stock} uds')),
                                      DataCell(Text(estado, style: TextStyle(color: colorEstado, fontWeight: FontWeight.bold))),
                                      DataCell(Text('\$${p.precioCop}')),
                                      DataCell(
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: BakeColors.alerta),
                                          onPressed: () => setState(() => store.products.removeWhere((x) => x.id == p.id)),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  if (_tab == 'Estado de entrega') ...[
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _kpiBox('Pendientes', '${store.orders.where((o) => o.stage == OrderStage.recibidoConfirmado).length}'),
                        _kpiBox('Preparando', '${store.orders.where((o) => o.stage == OrderStage.preparando).length}'),
                        _kpiBox('Con repartidor', '${store.orders.where((o) => o.stage == OrderStage.asignadoEnCamino).length}'),
                        _kpiBox('Entregados', '${store.orders.where((o) => o.stage == OrderStage.entregado).length}'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ...store.orders.map(
                      (o) => Card(
                        color: BakeColors.cremaTarjeta,
                        child: ListTile(
                          title: Text('#${o.id} • ${o.clienteNombre}'),
                          subtitle: Text('Estado: ${o.stage.name}'),
                          trailing: Wrap(
                            spacing: 6,
                            children: [
                              ElevatedButton(
                                onPressed: () => setState(() => store.updateBakeryOrderStage(o.id, OrderStage.recibidoConfirmado)),
                                child: const Text('Recibido'),
                              ),
                              ElevatedButton(
                                onPressed: () => setState(() => store.updateBakeryOrderStage(o.id, OrderStage.preparando)),
                                child: const Text('Preparando'),
                              ),
                              ElevatedButton(
                                onPressed: () => setState(() => store.updateBakeryOrderStage(o.id, OrderStage.asignadoEnCamino)),
                                child: const Text('Entregado a repartidor'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],

                  if (_tab == 'Reportes') ...[
                    const Text('Gráfica de ventas: verde = buenas ventas (≥ meta), rojo = ventas bajas', style: TextStyle(fontSize: 13)),
                    const SizedBox(height: 14),
                    Card(
                      color: BakeColors.cremaTarjeta,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: store.ventasSemanalesCop.entries.map((entry) {
                            final buena = entry.value >= store.metaVentaDiaria;
                            final ratio = (entry.value / 500000).clamp(0.1, 1.0);
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('${entry.key}: \$${entry.value} COP', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text(
                                        buena ? 'Buen día de ventas' : 'Día con ventas bajas',
                                        style: TextStyle(color: buena ? BakeColors.exito : BakeColors.alerta, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 12,
                                    color: buena ? BakeColors.exito : BakeColors.alerta,
                                    backgroundColor: BakeColors.arenaSuave,
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],

                  if (_tab == 'Historial') ...[
                    const Text('Historial de pedidos, compras de insumos y ventas', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...store.orders.map(
                      (o) => Card(
                        child: ListTile(
                          title: Text('Venta Pedido #${o.id} • \$${o.totalPagar} COP'),
                          subtitle: Text('Cliente: ${o.clienteNombre} • Estado: ${o.stage.name}'),
                        ),
                      ),
                    ),
                  ],

                  if (_tab == 'Clientes')
                    ...store.clientesPanaderia.map(
                      (c) => Card(
                        child: ListTile(
                          title: Text(c.nombre),
                          subtitle: Text('Antigüedad: ${c.antiguedad} • Pedidos: ${c.pedidosRealizados}'),
                          trailing: Text('Descuento: ${c.descuentoAsignado}'),
                        ),
                      ),
                    ),

                  if (_tab == 'Perfil')
                    Card(
                      color: BakeColors.cremaTarjeta,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: BakeColors.arenaSuave,
                                  backgroundImage: AssetImage(avatarAsset),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(bakeryTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                      Text('Encargado: $ownerName • $cityName', style: const TextStyle(fontSize: 12, color: BakeColors.textoSecundario)),
                                      InkWell(
                                        onTap: _openEditBakeryProfileDialog,
                                        child: const Text(
                                          'Editar mi perfil',
                                          style: TextStyle(color: BakeColors.caramelo, fontSize: 12, decoration: TextDecoration.underline),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  children: [
                                    Text('${store.products.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const Text('Productos', style: TextStyle(fontSize: 12)),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text('${store.clientesPanaderia.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const Text('Clientes', style: TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                _quickTile(Icons.inventory_2_outlined, 'Inventario', () => setState(() => _tab = 'Inventario')),
                                _quickTile(Icons.receipt_long, 'Historial', () => setState(() => _tab = 'Historial')),
                                _quickTile(Icons.settings, 'Ajustes', () => setState(() => _tab = 'Ajustes')),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (_tab == 'Pedidos' || _tab == 'Ajustes')
                    Card(
                      color: BakeColors.cremaTarjeta,
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.storefront)),
                        title: Text(bakeryTitle),
                        subtitle: Text('Encargado: $ownerName • Ciudad: $cityName'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpiBox(String title, String value) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BakeColors.cremaTarjeta,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BakeColors.arenaSuave),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(color: BakeColors.textoSecundario, fontSize: 12)),
        ],
      ),
    );
  }
}