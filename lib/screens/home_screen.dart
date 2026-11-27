import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/bake_store.dart';
import '../theme/bake_theme.dart';
import '../widgets/bake_drawer_y_header.dart';
import '../widgets/interactive_media.dart';
import '../widgets/nearby_bakeries_map_section.dart';
import 'admin_screen.dart';
import 'auth_screen.dart';
import 'bakery_screen.dart';
import 'cart_y_pedido_screen.dart';
import 'client_screen.dart';
import 'courier_screen.dart';

class HomeScreen extends StatefulWidget {
  final BakeStore store;
  const HomeScreen({super.key, required this.store});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _discountsKey = GlobalKey();
  final GlobalKey _promotionsKey = GlobalKey();
  final GlobalKey _favoritesKey = GlobalKey();
  final GlobalKey _catalogKey = GlobalKey();
  final GlobalKey _bakeriesKey = GlobalKey();
  final GlobalKey _historyKey = GlobalKey();
  final GlobalKey _reviewsKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  bool _sidebarVisible = true;
  String _selectedMenu = 'INICIO';
  String _selectedCategory = 'Todos';
  String _productSearch = '';
  String _reviewFilter = 'Por panadería';
  String _reviewTargetType = 'POR PANADERÍA';
  String _reviewTargetOption = 'Horno de la Abuela';
  String _optionSearchQuery = '';
  int _stars = 5;

  final _authorCtrl = TextEditingController();
  final _otherTopicCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();

  final List<String> _menuItems = const [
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

  final List<String> _serviceOptions = const [
    'Entrega a domicilio',
    'Atención al cliente',
    'Tiempo de preparación',
    'Empaque del pedido',
    'Estado del pedido',
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    _authorCtrl.dispose();
    _otherTopicCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  void _onSidebarSelect(String item) {
    setState(() {
      _selectedMenu = item;
    });

    if (item == 'INICIO') {
      _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      return;
    }

    GlobalKey? targetKey;
    if (item == 'DESCUENTOS') {
      targetKey = _discountsKey;
    } else if (item == 'PROMOCIONES') {
      targetKey = _promotionsKey;
    } else if (item == 'FAVORITOS') {
      targetKey = _favoritesKey;
    } else if (item == 'PRODUCTOS') {
      targetKey = _catalogKey;
    } else if (item == 'PANADERIAS CERCANAS') {
      targetKey = _bakeriesKey;
    } else if (item == 'NUESTRA HISTORIA') {
      targetKey = _historyKey;
    } else if (item == 'RESEÑAS Y COMENTARIOS') {
      targetKey = _reviewsKey;
    } else if (item == 'CONTACTO') {
      targetKey = _contactKey;
    }

    final ctx = targetKey?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    }
  }

  Future<void> _openAuthAndRouteByRole() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => AuthScreen(store: widget.store)));
    if (!mounted) return;
    final user = widget.store.currentUser;
    if (user == null) return;

    if (user.role == UserRole.cliente) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => ClientScreen(store: widget.store)));
    } else if (user.role == UserRole.panaderia) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => BakeryScreen(store: widget.store)));
    } else if (user.role == UserRole.repartidor) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => CourierScreen(store: widget.store)));
    } else if (user.role == UserRole.administrador) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => AdminScreen(store: widget.store)));
    }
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
                    activeColor: BakeColors.caramelo,
                    value: widget.store.notificacionesAceptadas,
                    onChanged: (val) {
                      widget.store.setNotificacionesConsent(val);
                      setModal(() {});
                      if (mounted) setState(() {});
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
                  if (mounted) setState(() {});
                  Navigator.pop(ctx);
                },
                child: const Text('Aceptar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitReview() {
    if (_authorCtrl.text.trim().isEmpty || _commentCtrl.text.trim().isEmpty) return;
    final objetivoFinal = _reviewTargetType == 'OTRO'
        ? (_otherTopicCtrl.text.trim().isEmpty ? 'Otro tema' : _otherTopicCtrl.text.trim())
        : _reviewTargetOption;

    widget.store.addReview(
      ReviewItem(
        id: 'r-${DateTime.now().millisecondsSinceEpoch}',
        autor: _authorCtrl.text.trim(),
        tipo: _reviewFilter,
        objetivo: objetivoFinal,
        estrellas: _stars,
        comentario: _commentCtrl.text.trim(),
        fecha: '27/11/2026',
      ),
    );
    _authorCtrl.clear();
    _otherTopicCtrl.clear();
    _commentCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reseña publicada.')));
  }

  Widget _productCard(ProductItem p, {String badgeLabel = 'OFERTA'}) {
    return InteractiveHoverCard(
      child: Container(
        width: 245,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: BakeColors.cremaTarjeta,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: BakeColors.arenaSuave),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                TapScaleImage(
                  assetPath: p.assetImage,
                  width: double.infinity,
                  height: 150,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                ),
                if (p.precioAnteriorCop != null || p.etiquetaEspecial.isNotEmpty)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: BakeColors.caramelo, borderRadius: BorderRadius.circular(6)),
                      child: Text(
                        p.precioAnteriorCop != null ? badgeLabel : p.etiquetaEspecial.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: InkWell(
                    onTap: () => widget.store.addToCart(p),
                    child: const CircleAvatar(
                      radius: 16,
                      backgroundColor: BakeColors.espresso,
                      child: Icon(Icons.add, color: Colors.white, size: 18),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.panaderia.toUpperCase(), style: const TextStyle(color: BakeColors.caramelo, fontSize: 10, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(p.nombre, style: const TextStyle(color: BakeColors.textoOscuro, fontWeight: FontWeight.bold, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('★ 4.8', style: TextStyle(color: BakeColors.trigoDorado, fontWeight: FontWeight.bold, fontSize: 12)),
                      Row(
                        children: [
                          if (p.precioAnteriorCop != null) ...[
                            Text('\$${p.precioAnteriorCop} COP', style: const TextStyle(color: BakeColors.textoSecundario, fontSize: 11, decoration: TextDecoration.lineThrough)),
                            const SizedBox(width: 6),
                          ],
                          Text('\$${p.precioCop} COP', style: const TextStyle(color: BakeColors.textoOscuro, fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _storyVisualCollage() {
    return SizedBox(
      height: 290,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 42,
            bottom: 36,
            child: TapScaleImage(
              assetPath: 'assets/pan.jpg',
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: BakeColors.cremaTarjeta,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TapScaleImage(
                    assetPath: 'assets/croissant.jpg',
                    width: 130,
                    height: 110,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: BakeColors.espresso,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '100% ARTESANAL',
                      style: TextStyle(
                        color: BakeColors.trigoDorado,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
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

  Widget _storyTextContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'NUESTRA HISTORIA',
          style: TextStyle(
            color: BakeColors.caramelo,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'El sabor de lo local, ahora más cerca',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Text(
          'BAKE GO nació para conectar a los amantes del buen pan con los artesanos que dan vida a cada barrio. Creemos en las recetas heredadas, los ingredientes honestos y el tiempo como ingrediente secreto.',
          style: TextStyle(color: BakeColors.textoSecundario, fontSize: 13, height: 1.45),
        ),
        SizedBox(height: 10),
        Text(
          'Cada mañana horneamos panes crujientes, pasteles caseros y antojos recién salidos del horno para llevar calidez y cercanía hasta tu mesa.',
          style: TextStyle(color: BakeColors.textoSecundario, fontSize: 13, height: 1.45),
        ),
        SizedBox(height: 16),
        Wrap(
          spacing: 24,
          runSpacing: 10,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('+45', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BakeColors.espresso)),
                Text('Panaderías locales', style: TextStyle(fontSize: 12, color: BakeColors.textoSecundario)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('+12 mil', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BakeColors.espresso)),
                Text('Pedidos entregados', style: TextStyle(fontSize: 12, color: BakeColors.textoSecundario)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('4.9', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BakeColors.caramelo)),
                Text('Valoración media', style: TextStyle(fontSize: 12, color: BakeColors.textoSecundario)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  InputDecoration _reviewInputDecoration({required String hintText, Widget? prefixIcon}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFF9E948E), fontSize: 13),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2DCD4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: BakeColors.caramelo, width: 1.5),
      ),
    );
  }

  Widget _reviewLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: BakeColors.textoOscuro,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _reviewForm(List<String> candidates) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFCF9F4),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'COMPARTE TU EXPERIENCIA',
            style: TextStyle(
              color: Color(0xFF8C4A1B),
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Deja tu reseña',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: BakeColors.textoOscuro,
            ),
          ),
          _reviewLabel('¿Qué deseas valorar?'),
          DropdownButtonFormField<String>(
            initialValue: _reviewTargetType,
            decoration: _reviewInputDecoration(hintText: 'Selecciona qué valorar'),
            items: const [
              DropdownMenuItem(value: 'POR PANADERÍA', child: Text('Una panadería')),
              DropdownMenuItem(value: 'POR PRODUCTO', child: Text('Un producto')),
              DropdownMenuItem(value: 'POR SERVICIO', child: Text('Un servicio')),
              DropdownMenuItem(value: 'OTRO', child: Text('Otro')),
            ],
            onChanged: (v) {
              if (v == null) return;
              setState(() {
                _reviewTargetType = v;
                _optionSearchQuery = '';
                if (v == 'POR PANADERÍA') {
                  _reviewTargetOption = widget.store.bakeries.first.nombre;
                } else if (v == 'POR PRODUCTO') {
                  _reviewTargetOption = widget.store.products.first.nombre;
                } else if (v == 'POR SERVICIO') {
                  _reviewTargetOption = _serviceOptions.first;
                }
              });
            },
          ),
          if (_reviewTargetType == 'POR PANADERÍA' || _reviewTargetType == 'POR PRODUCTO') ...[
            _reviewLabel('Selecciona una opción'),
            TextField(
              onChanged: (q) => setState(() => _optionSearchQuery = q),
              decoration: _reviewInputDecoration(
                hintText: _reviewTargetType == 'POR PANADERÍA' ? 'Buscar panadería...' : 'Buscar producto...',
                prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF8C827B)),
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: candidates.contains(_reviewTargetOption)
                  ? _reviewTargetOption
                  : (candidates.isNotEmpty ? candidates.first : null),
              decoration: _reviewInputDecoration(hintText: 'Elige una opción'),
              items: candidates.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
              onChanged: (v) => setState(() => _reviewTargetOption = v ?? ''),
            ),
          ] else if (_reviewTargetType == 'POR SERVICIO') ...[
            _reviewLabel('Selecciona una opción'),
            DropdownButtonFormField<String>(
              initialValue: _reviewTargetOption,
              decoration: _reviewInputDecoration(hintText: 'Tipo de servicio'),
              items: _serviceOptions.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
              onChanged: (v) => setState(() => _reviewTargetOption = v ?? _serviceOptions.first),
            ),
          ] else ...[
            _reviewLabel('Escribe de qué deseas opinar'),
            TextField(
              controller: _otherTopicCtrl,
              decoration: _reviewInputDecoration(hintText: 'Escribe el tema de tu opinión'),
            ),
          ],
          _reviewLabel('Tu nombre'),
          TextField(
            controller: _authorCtrl,
            decoration: _reviewInputDecoration(hintText: 'Escribe tu nombre'),
          ),
          _reviewLabel('Tu calificación'),
          Row(
            children: List.generate(
              5,
              (i) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: InkWell(
                  onTap: () => setState(() => _stars = i + 1),
                  child: Icon(
                    Icons.star,
                    size: 28,
                    color: i < _stars ? BakeColors.trigoDorado : const Color(0xFFDCD5CE),
                  ),
                ),
              ),
            ),
          ),
          _reviewLabel('Tu comentario'),
          TextField(
            controller: _commentCtrl,
            minLines: 4,
            maxLines: 5,
            decoration: _reviewInputDecoration(hintText: 'Cuéntanos cómo fue tu experiencia...'),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B3515),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _submitReview,
              child: const Text(
                'Publicar reseña',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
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
    final wide = MediaQuery.of(context).size.width >= 820;

    final discountProducts = store.products.where((p) => p.precioAnteriorCop != null).toList();
    final promotionProducts = store.products
        .where((p) =>
            p.etiquetaEspecial.toLowerCase().contains('promoc') ||
            p.etiquetaEspecial.toLowerCase().contains('oferta'))
        .toList();
    final favoriteProducts = store.products.where((p) => p.esFavorito).toList();

    final filteredProducts = store.products.where((p) {
      final matchesCat = _selectedCategory == 'Todos' || p.categoria == _selectedCategory;
      final matchesSearch = _productSearch.trim().isEmpty ||
          p.nombre.toLowerCase().contains(_productSearch.toLowerCase()) ||
          p.panaderia.toLowerCase().contains(_productSearch.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    final optionCandidates = _reviewTargetType == 'POR PANADERÍA'
        ? store.bakeries.map((b) => b.nombre).toList()
        : _reviewTargetType == 'POR PRODUCTO'
            ? store.products.map((p) => p.nombre).toList()
            : _serviceOptions;

    final filteredOptionCandidates = optionCandidates
        .where((o) => o.toLowerCase().contains(_optionSearchQuery.toLowerCase()))
        .toList();

    final matchingReviews = store.reviews
        .where((r) => _reviewFilter == 'Otro' ? r.tipo == 'Otro' : r.tipo.toLowerCase() == _reviewFilter.toLowerCase())
        .toList();

    return Scaffold(
      appBar: BakeTopBar(
        store: store,
        onToggleSidebar: () => setState(() => _sidebarVisible = !_sidebarVisible),
        onGlobalSearch: (q) {
          setState(() {
            _selectedMenu = 'PRODUCTOS';
            _productSearch = q;
          });
          _onSidebarSelect('PRODUCTOS');
        },
        onOpenCart: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CartYPedidoScreen(
              store: store,
              onGoToProducts: () => _onSidebarSelect('PRODUCTOS'),
            ),
          ),
        ),
        onOpenAuth: _openAuthAndRouteByRole,
        onOpenNotifications: _openNotificationsModal,
        onConfirmLogout: () async {
          final ok = await confirmLogoutDialog(context);
          if (ok) store.logout();
        },
      ),
      body: Row(
        children: [
          BakeCollapsibleSidebar(
            visible: _sidebarVisible,
            items: _menuItems,
            selectedItem: _selectedMenu,
            onSelect: _onSidebarSelect,
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero
                  Stack(
                    children: [
                      TapScaleImage(assetPath: 'assets/panes1.jpg', width: double.infinity, height: 400, borderRadius: BorderRadius.zero),
                      Container(
                        height: 400,
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        color: Colors.black.withValues(alpha: 0.44),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('DE NUESTROS HORNOS A TU MESA', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.2)),
                            const Text('¡Bienvenido a\nBAKE GO!', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, height: 1.1)),
                            const SizedBox(height: 8),
                            const Text('Descubre el aroma, el sabor y el cariño de las mejores panaderías artesanales cerca de ti.', style: TextStyle(color: Colors.white70, fontSize: 13)),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              children: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: BakeColors.caramelo, foregroundColor: Colors.white),
                                  onPressed: () => _onSidebarSelect('PRODUCTOS'),
                                  child: const Text('Ver Productos'),
                                ),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54)),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CartYPedidoScreen(
                                        store: store,
                                        onGoToProducts: () => _onSidebarSelect('PRODUCTOS'),
                                      ),
                                    ),
                                  ),
                                  child: const Text('Hacer Pedido'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // 1. Sección separada: DESCUENTOS
                  Container(
                    key: _discountsKey,
                    width: double.infinity,
                    color: BakeColors.cremaFondo,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('REBAJAS ESPECIALES', style: TextStyle(color: BakeColors.caramelo, fontSize: 10, fontWeight: FontWeight.bold)),
                        const Text('Descuentos', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        CarouselWithArrows(
                          height: 255,
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: discountProducts.map((p) => _productCard(p, badgeLabel: 'DESCUENTO')).toList(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 2. Sección separada: PROMOCIONES
                  Container(
                    key: _promotionsKey,
                    width: double.infinity,
                    color: BakeColors.arenaSuave,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('COMBOS Y TEMPORADA', style: TextStyle(color: BakeColors.caramelo, fontSize: 10, fontWeight: FontWeight.bold)),
                        const Text('Promociones', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        CarouselWithArrows(
                          height: 255,
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: promotionProducts.map((p) => _productCard(p, badgeLabel: 'PROMOCIÓN')).toList(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 3. Sección separada: FAVORITOS
                  Container(
                    key: _favoritesKey,
                    width: double.infinity,
                    color: BakeColors.espresso,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('LOS MÁS QUERIDOS', style: TextStyle(color: BakeColors.trigoDorado, fontSize: 10, fontWeight: FontWeight.bold)),
                        const Text('Favoritos', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        CarouselWithArrows(
                          height: 86,
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: favoriteProducts.map((p) {
                                  return InteractiveHoverCard(
                                    child: Container(
                                      width: 225,
                                      margin: const EdgeInsets.only(right: 12),
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: BakeColors.espressoOscuro,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: Colors.white12),
                                      ),
                                      child: Row(
                                        children: [
                                          TapScaleImage(assetPath: p.assetImage, width: 56, height: 56),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(p.nombre, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                                                Text('\$${p.precioCop} COP', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 4. Catálogo general de PRODUCTOS
                  Container(
                    key: _catalogKey,
                    width: double.infinity,
                    color: BakeColors.cremaFondo,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          runSpacing: 10,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('RECIÉN HORNEADO, MEJOR PRECIO', style: TextStyle(color: BakeColors.caramelo, fontSize: 10, fontWeight: FontWeight.bold)),
                                Text('Productos', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            SizedBox(
                              width: 230,
                              child: TextField(
                                onChanged: (v) => setState(() => _productSearch = v),
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText: 'Buscar productos...',
                                  prefixIcon: const Icon(Icons.search, size: 18),
                                  filled: true,
                                  fillColor: BakeColors.cremaTarjeta,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: ['Todos', 'Panes', 'Pasteles', 'Postres', 'Galletas', 'Bebidas'].map((cat) {
                            final sel = _selectedCategory == cat;
                            return ChoiceChip(
                              label: Text(cat),
                              selected: sel,
                              selectedColor: BakeColors.espresso,
                              labelStyle: TextStyle(color: sel ? Colors.white : BakeColors.textoOscuro, fontSize: 12),
                              onSelected: (_) => setState(() => _selectedCategory = cat),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        CarouselWithArrows(
                          height: 255,
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(children: filteredProducts.map((p) => _productCard(p)).toList()),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Panaderías cercanas y Nuestra Historia
                  Container(
                    color: BakeColors.cremaFondo,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          key: _bakeriesKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('TU BARRIO SABE MEJOR', style: TextStyle(color: BakeColors.caramelo, fontSize: 10, fontWeight: FontWeight.bold)),
                              const Text('Panaderías Cercanas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),
                              NearbyBakeriesMapSection(bakeries: store.bakeries),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        Container(
                          key: _historyKey,
                          child: wide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(flex: 5, child: _storyVisualCollage()),
                                    const SizedBox(width: 24),
                                    Expanded(flex: 6, child: _storyTextContent()),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _storyVisualCollage(),
                                    const SizedBox(height: 18),
                                    _storyTextContent(),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),

                  // Reseñas y Comentarios
                  Container(
                    key: _reviewsKey,
                    color: BakeColors.arenaSuave,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('HISTORIAS CON BUEN SABOR', style: TextStyle(color: BakeColors.caramelo, fontSize: 10, fontWeight: FontWeight.bold)),
                        const Text('Reseñas y Comentarios', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: ['Por panadería', 'Por producto', 'Por servicio', 'Otro'].map((f) {
                            final sel = _reviewFilter == f;
                            return ChoiceChip(
                              label: Text(f),
                              selected: sel,
                              selectedColor: BakeColors.espresso,
                              labelStyle: TextStyle(color: sel ? Colors.white : BakeColors.textoOscuro, fontSize: 12),
                              onSelected: (_) => setState(() => _reviewFilter = f),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 6,
                                child: Column(
                                  children: matchingReviews
                                      .map(
                                        (r) => InteractiveHoverCard(
                                          child: Card(
                                            color: BakeColors.cremaTarjeta,
                                            child: ListTile(
                                              title: Text('${r.autor} • ${r.objetivo}'),
                                              subtitle: Text('${'★' * r.estrellas}\n${r.comentario}'),
                                              trailing: Text(r.fecha, style: const TextStyle(fontSize: 11)),
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                              const SizedBox(width: 18),
                              Expanded(flex: 5, child: _reviewForm(filteredOptionCandidates)),
                            ],
                          )
                        else
                          Column(
                            children: [
                              ...matchingReviews.map(
                                (r) => InteractiveHoverCard(
                                  child: Card(
                                    color: BakeColors.cremaTarjeta,
                                    child: ListTile(
                                      title: Text('${r.autor} • ${r.objetivo}'),
                                      subtitle: Text('${'★' * r.estrellas}\n${r.comentario}'),
                                      trailing: Text(r.fecha, style: const TextStyle(fontSize: 11)),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              _reviewForm(filteredOptionCandidates),
                            ],
                          ),
                      ],
                    ),
                  ),

                  // Contacto / Footer
                  Container(
                    key: _contactKey,
                    width: double.infinity,
                    color: BakeColors.espresso,
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWideFooter = constraints.maxWidth >= 720;
                            final brandCol = SizedBox(
                              width: isWideFooter ? null : 240,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TapScaleImage(
                                        assetPath: 'assets/logo.png',
                                        width: 34,
                                        height: 34,
                                        borderRadius: BorderRadius.circular(17),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'BAKE GO',
                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'El sabor de tu barrio, directo a tu puerta.',
                                    style: TextStyle(color: Colors.white70, fontSize: 11.5),
                                  ),
                                ],
                              ),
                            );

                            final exploreCol = SizedBox(
                              width: isWideFooter ? null : 150,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Explora',
                                    style: TextStyle(
                                      color: BakeColors.trigoDorado,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text('Inicio', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                  Text('Productos', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                  Text('Promociones', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                ],
                              ),
                            );

                            final knowUsCol = SizedBox(
                              width: isWideFooter ? null : 185,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Conócenos',
                                    style: TextStyle(
                                      color: BakeColors.trigoDorado,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text('Nosotros', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                  Text('Panaderías Cercanas', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                  Text('Contacto • +57 601 555 0199', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                ],
                              ),
                            );

                            final followUsCol = SizedBox(
                              width: isWideFooter ? null : 195,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Síguenos',
                                    style: TextStyle(
                                      color: BakeColors.trigoDorado,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.camera_alt, color: Colors.white70, size: 16),
                                      SizedBox(width: 8),
                                      Icon(Icons.facebook, color: Colors.white70, size: 16),
                                      SizedBox(width: 8),
                                      Icon(Icons.play_circle_fill, color: Colors.white70, size: 16),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Recetas, historias y antojos diarios.',
                                    style: TextStyle(color: Colors.white70, fontSize: 11.5),
                                  ),
                                ],
                              ),
                            );

                            if (isWideFooter) {
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 3, child: brandCol),
                                  Expanded(flex: 2, child: exploreCol),
                                  Expanded(flex: 3, child: knowUsCol),
                                  Expanded(flex: 3, child: followUsCol),
                                ],
                              );
                            }

                            return Wrap(
                              spacing: 28,
                              runSpacing: 18,
                              children: [brandCol, exploreCol, knowUsCol, followUsCol],
                            );
                          },
                        ),
                        const Divider(color: Colors.white24, height: 24),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWideLegal = constraints.maxWidth >= 600;
                            if (isWideLegal) {
                              return const Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '© 2026 BAKE GO. Todos los derechos reservados.',
                                    style: TextStyle(color: Colors.white54, fontSize: 11),
                                  ),
                                  Text(
                                    'Política de privacidad   •   Términos y condiciones',
                                    style: TextStyle(color: Colors.white70, fontSize: 11),
                                  ),
                                ],
                              );
                            }
                            return const Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              runSpacing: 8,
                              children: [
                                Text(
                                  '© 2026 BAKE GO. Todos los derechos reservados.',
                                  style: TextStyle(color: Colors.white54, fontSize: 11),
                                ),
                                Text(
                                  'Política de privacidad   •   Términos y condiciones',
                                  style: TextStyle(color: Colors.white70, fontSize: 11),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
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
}