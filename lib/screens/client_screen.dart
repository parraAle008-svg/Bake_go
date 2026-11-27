import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/bake_store.dart';
import '../theme/bake_theme.dart';
import '../widgets/interactive_media.dart';

class ClientScreen extends StatefulWidget {
  final BakeStore store;
  const ClientScreen({super.key, required this.store});

  @override
  State<ClientScreen> createState() => _ClientScreenState();
}

class _ClientScreenState extends State<ClientScreen> {
  String _section = 'Novedades';
  final _casaCtrl = TextEditingController();
  final _trabajoCtrl = TextEditingController();

  @override
  void dispose() {
    _casaCtrl.dispose();
    _trabajoCtrl.dispose();
    super.dispose();
  }

  void _openEditProfileDialog() {
    final user = widget.store.currentUser;
    final nameCtrl = TextEditingController(text: user?.nombre ?? 'Laura Gómez');
    final phoneCtrl = TextEditingController(text: user?.telefono ?? '+57 310 456 7890');
    final photoCtrl = TextEditingController(text: user?.fotoPerfilPng ?? 'assets/perfil.jpg');

    showDialog(
      context: context,
      builder: (ctx) => BlurredModalBackdrop(
        child: AlertDialog(
          backgroundColor: BakeColors.cremaTarjeta,
          title: const Text('Editar perfil'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Teléfono')),
              TextField(controller: photoCtrl, decoration: const InputDecoration(labelText: 'Ruta de imagen de perfil')),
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
                        nombre: nameCtrl.text.trim().isEmpty ? old.nombre : nameCtrl.text.trim(),
                        email: old.email,
                        password: old.password,
                        telefono: phoneCtrl.text.trim().isEmpty ? old.telefono : phoneCtrl.text.trim(),
                        ciudad: old.ciudad,
                        nombrePanaderia: old.nombrePanaderia,
                        tipoVehiculo: old.tipoVehiculo,
                        placa: old.placa,
                        colorVehiculo: old.colorVehiculo,
                        modeloVehiculo: old.modeloVehiculo,
                        fotoPerfilPng: photoCtrl.text.trim().isEmpty ? old.fotoPerfilPng : photoCtrl.text.trim(),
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

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final nombre = store.currentUser?.nombre ?? 'Laura Gómez';
    final tel = store.currentUser?.telefono ?? '+57 310 456 7890';
    final avatarAsset = store.currentUser?.fotoPerfilPng ?? 'assets/perfil.jpg';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cliente — BAKE GO'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
            icon: const Icon(Icons.home, color: Colors.white),
            label: const Text('Página principal', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (_, constraints) {
          final isMobile = constraints.maxWidth < 700;
          final content = SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_section, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (_section == 'Novedades')
                  CarouselWithArrows(
                    height: 230,
                    autoPlay: true,
                    autoPlayInterval: const Duration(seconds: 4),
                    children: [
                      _fullBannerNovelty('Promociones por temporada en tortas y panes', 'assets/tarta_frutos_rojos.jpg'),
                      _fullBannerNovelty('Descuentos especiales y favoritos del barrio', 'assets/croissant.jpg'),
                      _fullBannerNovelty('Horneados recién salidos para fechas especiales', 'assets/pan_masa_madre.jpg'),
                    ],
                  ),
                if (_section == 'Cupones y mensajes') ...[
                  Card(
                    color: BakeColors.cremaTarjeta,
                    child: ListTile(
                      leading: const Icon(Icons.confirmation_number, color: BakeColors.caramelo),
                      title: const Text('Cupón de ahorro: \$5.000 COP • Cupón de envío: \$3.000 COP'),
                    ),
                  ),
                  ...store.mensajesApp.map(
                    (m) => InteractiveHoverCard(
                      child: Card(
                        color: BakeColors.cremaTarjeta,
                        child: ListTile(leading: const Icon(Icons.mail_outline), title: Text(m)),
                      ),
                    ),
                  ),
                ],
                if (_section == 'Perfil')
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
                                    Text(nombre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    InkWell(
                                      onTap: _openEditProfileDialog,
                                      child: const Text('Editar mi perfil', style: TextStyle(color: BakeColors.caramelo, fontSize: 12, decoration: TextDecoration.underline)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(children: [Text('2', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('Cupones', style: TextStyle(fontSize: 12))]),
                              Column(children: [Text('Ver', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('Métodos de pago', style: TextStyle(fontSize: 12))]),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _quickTile(Icons.support_agent, 'Ayuda', () => setState(() => _section = 'Centro de ayuda')),
                              _quickTile(Icons.receipt_long, 'Historial', () => setState(() => _section = 'Historial')),
                              _quickTile(Icons.settings, 'Ajustes', () => setState(() => _section = 'Ajustes')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_section == 'Ajustes')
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
                                radius: 24,
                                backgroundColor: BakeColors.arenaSuave,
                                backgroundImage: AssetImage(avatarAsset),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  Text(tel, style: const TextStyle(color: BakeColors.textoSecundario, fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          const Text('Preferencias de BAKE GO', style: TextStyle(fontWeight: FontWeight.bold)),
                          ListTile(
                            leading: const Icon(Icons.home_outlined),
                            title: Text('Dirección de casa: ${store.direccionActiva}'),
                            onTap: () {
                              _casaCtrl.text = store.direccionActiva;
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Dirección de casa'),
                                  content: TextField(controller: _casaCtrl),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
                                    ElevatedButton(
                                      onPressed: () {
                                        if (_casaCtrl.text.trim().isNotEmpty) {
                                          setState(() => store.direccionActiva = _casaCtrl.text.trim());
                                        }
                                        Navigator.pop(ctx);
                                      },
                                      child: const Text('Guardar'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.work_outline),
                            title: Text('Dirección de trabajo: ${store.direccionTrabajo}'),
                            onTap: () {
                              _trabajoCtrl.text = store.direccionTrabajo;
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Dirección de trabajo'),
                                  content: TextField(controller: _trabajoCtrl),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
                                    ElevatedButton(
                                      onPressed: () {
                                        if (_trabajoCtrl.text.trim().isNotEmpty) {
                                          setState(() => store.direccionTrabajo = _trabajoCtrl.text.trim());
                                        }
                                        Navigator.pop(ctx);
                                      },
                                      child: const Text('Guardar'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const ListTile(
                            leading: Icon(Icons.pin_outlined),
                            title: Text('Verificación de código PIN al recibir pedido'),
                            subtitle: Text('Entrega el PIN de tu recibo al repartidor'),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_section == 'Centro de ayuda')
                  const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Ayuda BAKE GO: hola@bakego.co • +57 601 555 0199'))),
                if (_section == 'Historial') ...[
                  const Text('Historial de compras y pedidos', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...store.orders.map(
                    (o) => Card(
                      child: ListTile(
                        title: Text('Pedido #${o.id} • ${o.panaderiaNombre}'),
                        subtitle: Text('Total: \$${o.totalPagar} COP • Estado: ${o.stage.name}'),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );

          if (isMobile) return content;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 215,
                color: BakeColors.barraLateral,
                child: ListView(
                  children: ['Novedades', 'Cupones y mensajes', 'Perfil', 'Centro de ayuda', 'Historial', 'Ajustes']
                      .map((s) => ListTile(
                            dense: true,
                            title: Text(s, style: TextStyle(color: _section == s ? BakeColors.trigoDorado : Colors.white)),
                            onTap: () => setState(() => _section = s),
                          ))
                      .toList(),
                ),
              ),
              Expanded(child: content),
            ],
          );
        },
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

  Widget _fullBannerNovelty(String descripcion, String asset) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(asset, fit: BoxFit.cover),
          Container(
            alignment: Alignment.bottomLeft,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.68)],
              ),
            ),
            child: Text(
              descripcion,
              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}