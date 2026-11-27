import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/bake_store.dart';
import '../theme/bake_theme.dart';
import '../widgets/bake_drawer_y_header.dart';
import '../widgets/interactive_media.dart';
import 'auth_screen.dart';

class CartYPedidoScreen extends StatefulWidget {
  final BakeStore store;
  final VoidCallback? onGoToProducts;
  final ValueChanged<String>? onSelectSection;

  const CartYPedidoScreen({
    super.key,
    required this.store,
    this.onGoToProducts,
    this.onSelectSection,
  });

  @override
  State<CartYPedidoScreen> createState() => _CartYPedidoScreenState();
}

class _CartYPedidoScreenState extends State<CartYPedidoScreen> {
  String _paymentMethod = 'Tarjeta';
  BakeOrder? _lastReceipt;
  bool _sidebarVisible = true;
  String _selectedMenu = 'INICIO';

  static const List<String> _menuItems = [
    'INICIO',
    'DESCUENTOS',
    'PROMOCIONES',
    'FAVORITOS',
    'PRODUCTOS',
    'PANADERIAS CERCANAS',
    'NUESTRA HISTORIA',
    'RESEÑAS Y COMENTARIOS',
    'CONTACTO',
  ];

  String _formatCop(int amount) {
    final formatted = amount.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
    return '\$$formatted COP';
  }

  void _handleSectionSelect(String item) {
    setState(() => _selectedMenu = item);
    Navigator.pop(context);
    if (item == 'PRODUCTOS') {
      widget.onGoToProducts?.call();
    }
    widget.onSelectSection?.call(item);
  }

  void _openNotificationsModal() {
    showDialog(
      context: context,
      builder: (ctx) => BlurredModalBackdrop(
        child: StatefulBuilder(
          builder: (ctx, setModal) => AlertDialog(
            backgroundColor: BakeColors.cremaTarjeta,
            title: const Text('Notificaciones BAKE GO'),
            content: SizedBox(
              width: 390,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: const Text('Recibir notificaciones'),
                    value: widget.store.notificacionesAceptadas,
                    onChanged: (val) {
                      widget.store.setNotificacionesConsent(val);
                      setModal(() {});
                    },
                  ),
                  const Divider(),
                  if (!widget.store.notificacionesAceptadas)
                    const Text('Acepta las notificaciones para ver avisos de ofertas y pedidos.')
                  else if (widget.store.notificaciones.isEmpty)
                    const Text('Notificaciones activadas. Aún no tienes avisos nuevos.')
                  else
                    ...widget.store.notificaciones.take(6).map(
                          (n) => InteractiveHoverCard(
                            child: ListTile(
                              dense: true,
                              leading: const Icon(Icons.notifications_active, color: BakeColors.caramelo),
                              title: Text(n.titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(n.mensaje),
                            ),
                          ),
                        ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: BakeColors.caramelo, foregroundColor: Colors.white),
                onPressed: () {
                  widget.store.setNotificacionesConsent(true);
                  setModal(() {});
                },
                child: const Text('Aceptar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onContinueOrder() {
    if (widget.store.cart.isEmpty) return;
    showDialog(
      context: context,
      builder: (ctx) => BlurredModalBackdrop(
        child: AlertDialog(
          backgroundColor: BakeColors.cremaTarjeta,
          title: const Text('Revisar pedido'),
          content: const Text('¿Deseas confirmar tu pedido o volver a editarlo?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Editar pedido'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: BakeColors.caramelo, foregroundColor: Colors.white),
              onPressed: () {
                Navigator.pop(ctx);
                _openReceiptAndPaymentModal();
              },
              child: const Text('Confirmar pedido'),
            ),
          ],
        ),
      ),
    );
  }

  void _openReceiptAndPaymentModal() {
    final subtotal = widget.store.cartSubtotal;
    const tarifaPedido = 2500;
    const tarifaEntrega = 6000;
    final cuponAhorro = widget.store.cuponDescuentoDisponible;
    final cuponEntrega = widget.store.cuponEnvioDisponible;
    final total = (subtotal + tarifaPedido + tarifaEntrega - cuponAhorro - cuponEntrega).clamp(0, 99999999);

    showDialog(
      context: context,
      builder: (ctx) => BlurredModalBackdrop(
        child: StatefulBuilder(
          builder: (ctx, setModal) => AlertDialog(
            backgroundColor: BakeColors.cremaTarjeta,
            title: const Text('Recibo y Pago — BAKE GO'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total de artículos: ${_formatCop(subtotal)}'),
                Text('Tarifa del pedido: ${_formatCop(tarifaPedido)}'),
                Text('Cupones de ahorro: -${_formatCop(cuponAhorro)}'),
                Text('Tarifa de entrega: ${_formatCop(tarifaEntrega)}'),
                Text('Cupón de entrega: -${_formatCop(cuponEntrega)}'),
                const Divider(),
                Text(
                  'Total a pagar: ${_formatCop(total)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _paymentMethod,
                  decoration: const InputDecoration(labelText: 'Método de pago'),
                  items: const [
                    DropdownMenuItem(value: 'Efectivo', child: Text('Efectivo')),
                    DropdownMenuItem(value: 'Tarjeta', child: Text('Tarjeta')),
                    DropdownMenuItem(value: 'Nequi / PSE', child: Text('Nequi / PSE')),
                  ],
                  onChanged: (v) => setModal(() => _paymentMethod = v ?? 'Tarjeta'),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: BakeColors.espresso, foregroundColor: Colors.white),
                onPressed: () {
                  final order = widget.store.createAndPayOrder(metodoPago: _paymentMethod);
                  Navigator.pop(ctx);
                  setState(() => _lastReceipt = order);
                },
                child: const Text('Pagar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyCartCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 64),
      decoration: BoxDecoration(
        color: const Color(0xFFFCF9F4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5DFD5)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            size: 38,
            color: Color(0xFF6E6259),
          ),
          const SizedBox(height: 18),
          const Text(
            'Tu carrito está vacío',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 28,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1E140E),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Explora el catálogo y agrega tus productos favoritos.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: Color(0xFF7D736B),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 42,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5A2B11),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                widget.onGoToProducts?.call();
              },
              child: const Text(
                'Ver productos',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartItemsCard(BakeStore store) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFCF9F4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5DFD5)),
      ),
      child: Column(
        children: List.generate(store.cart.length, (index) {
          final line = store.cart[index];
          final isLast = index == store.cart.length - 1;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            decoration: BoxDecoration(
              border: isLast
                  ? null
                  : const Border(
                      bottom: BorderSide(color: Color(0xFFECE6DC)),
                    ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TapScaleImage(
                  assetPath: line.product.assetImage,
                  width: 96,
                  height: 76,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.product.panaderia.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFF9C5221),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        line.product.nombre,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          color: Color(0xFF1E140E),
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatCop(line.subtotal),
                        style: const TextStyle(
                          color: Color(0xFF1E140E),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Container(
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFE2DCD2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () => setState(() => store.decrementCart(line.product.id)),
                        child: const SizedBox(
                          width: 32,
                          height: 34,
                          child: Icon(Icons.remove, size: 14, color: Color(0xFF4A3D35)),
                        ),
                      ),
                      Container(
                        width: 28,
                        alignment: Alignment.center,
                        child: Text(
                          '${line.cantidad}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E140E),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => setState(() => store.incrementCart(line.product.id)),
                        child: const SizedBox(
                          width: 32,
                          height: 34,
                          child: Icon(Icons.add, size: 14, color: Color(0xFF4A3D35)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _orderSummaryCard(BakeStore store) {
    final totalUnits = store.cart.fold<int>(0, (acc, item) => acc + item.cantidad);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF2B1408),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Resumen del pedido',
            style: TextStyle(
              fontFamily: 'Georgia',
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Productos',
                style: TextStyle(color: Color(0xFFD7C8BC), fontSize: 13),
              ),
              Text(
                '$totalUnits',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Domicilio',
                style: TextStyle(color: Color(0xFFD7C8BC), fontSize: 13),
              ),
              Text(
                'Por calcular',
                style: TextStyle(
                  color: Color(0xFFE7D9CD),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Color(0xFF4B3020), height: 1),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _formatCop(store.cartSubtotal),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 44,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9C5221),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _onContinueOrder,
              child: const Text(
                'Continuar con el pedido',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final trackingOrder = _lastReceipt ?? store.activeOrder;
    final totalUnits = store.cart.fold<int>(0, (acc, item) => acc + item.cantidad);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F2EA),
      appBar: BakeTopBar(
        store: store,
        onToggleSidebar: () => setState(() => _sidebarVisible = !_sidebarVisible),
        onGlobalSearch: (q) {
          Navigator.pop(context);
          widget.onGoToProducts?.call();
        },
        onOpenCart: () {},
        onOpenAuth: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AuthScreen(store: store)),
          );
          if (mounted) setState(() {});
        },
        onOpenNotifications: _openNotificationsModal,
        onConfirmLogout: () async {
          final ok = await confirmLogoutDialog(context);
          if (ok) {
            store.logout();
            if (mounted) setState(() {});
          }
        },
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BakeCollapsibleSidebar(
            visible: _sidebarVisible,
            items: _menuItems,
            selectedItem: _selectedMenu,
            onSelect: _handleSectionSelect,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            widget.onGoToProducts?.call();
                          },
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_back, size: 14, color: Color(0xFF8C4A1B)),
                              SizedBox(width: 6),
                              Text(
                                'Seguir comprando',
                                style: TextStyle(
                                  color: Color(0xFF8C4A1B),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                      const Text(
                        'TU PEDIDO',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: Color(0xFF9C5221),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Carrito de compras',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          color: Color(0xFF1E140E),
                          fontSize: 38,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$totalUnits ${totalUnits == 1 ? 'producto agregado' : 'productos agregados'}',
                        textAlign: TextAlign.left,
                        style: const TextStyle(color: Color(0xFF7D736B), fontSize: 13),
                      ),
                      const SizedBox(height: 28),
                      if (store.cart.isEmpty)
                        _emptyCartCard()
                      else
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 780;
                            if (isWide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 7, child: _cartItemsCard(store)),
                                  const SizedBox(width: 28),
                                  SizedBox(width: 310, child: _orderSummaryCard(store)),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                _cartItemsCard(store),
                                const SizedBox(height: 20),
                                _orderSummaryCard(store),
                              ],
                            );
                          },
                        ),
                      if (_lastReceipt != null) ...[
                        const SizedBox(height: 24),
                        Card(
                          color: BakeColors.cremaTarjeta,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Recibo de Pago — Pedido #${_lastReceipt!.id}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                const Divider(),
                                Text('Artículos: ${_formatCop(_lastReceipt!.subtotalArticulos)}'),
                                Text('Tarifa del pedido: ${_formatCop(_lastReceipt!.tarifaPedido)}'),
                                Text('Cupón de ahorro: -${_formatCop(_lastReceipt!.cuponAhorro)}'),
                                Text('Tarifa de entrega: ${_formatCop(_lastReceipt!.tarifaEntrega)}'),
                                Text('Cupón de entrega: -${_formatCop(_lastReceipt!.cuponEntrega)}'),
                                Text('Método de pago: ${_lastReceipt!.metodoPago}'),
                                Text('Total pagado: ${_formatCop(_lastReceipt!.totalPagar)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 10),
                                RichText(
                                  text: TextSpan(
                                    style: const TextStyle(color: BakeColors.textoOscuro, fontSize: 15),
                                    children: [
                                      const TextSpan(text: 'PIN de entrega para el repartidor: '),
                                      TextSpan(
                                        text: _lastReceipt!.pinEntrega,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: BakeColors.caramelo),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (trackingOrder != null) ...[
                        const SizedBox(height: 24),
                        const Text('Mapa y Estado del Pedido en Tiempo Real', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: BakeColors.arenaSuave, borderRadius: BorderRadius.circular(14)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Repartidor: ${trackingOrder.repartidorNombre ?? "Asignando repartidor..."}'),
                              Text('Trayecto: ${trackingOrder.panaderiaNombre} → ${trackingOrder.direccionEntrega}'),
                              Text('Tiempo estimado de entrega: ${trackingOrder.minutosRestantes} min'),
                              const SizedBox(height: 14),
                              _stageRow(Icons.edit_note, 'Pedido recibido y confirmado', trackingOrder.stage.index >= 0),
                              _stageRow(Icons.soup_kitchen, 'La panadería está preparando el pedido', trackingOrder.stage.index >= 1),
                              _stageRow(Icons.two_wheeler, 'Repartidor asignado / en camino', trackingOrder.stage.index >= 2),
                              _stageRow(Icons.location_pin, 'Entrega en tu dirección', trackingOrder.stage.index >= 3),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stageRow(IconData icon, String label, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: active ? BakeColors.caramelo : Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontWeight: active ? FontWeight.bold : FontWeight.normal),
            ),
          ),
        ],
      ),
    );
  }
}