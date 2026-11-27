import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_models.dart';

class BakeStore extends ChangeNotifier {
  static const List<String> colombianCities = [
    'Bogotá',
    'Medellín',
    'Cali',
    'Barranquilla',
    'Cartagena',
    'Bucaramanga',
    'Pereira',
    'Manizales',
    'Santa Marta',
    'Cúcuta',
    'Ibagué',
    'Villavicencio'
    'otro',
  ];

  static const List<String> vehicleTypes = [
    'Motocicleta',
    'Bicicleta',
    'Automóvil',
    'Patineta eléctrica'
    'otro',
  ];

  static const List<String> authorizedAdminEmails = [
    'admin@bakego.co',
    'gerencia@bakego.co',
    'director@bakego.co',
  ];

  bool notificacionesAceptadas = false;
  final List<AppNotification> notificaciones = [];

  final List<RegisteredUser> registeredUsers = [
    RegisteredUser(
      id: 'u-1',
      role: UserRole.cliente,
      nombre: 'Andrés Contreras',
      email: 'cliente@bakego.co',
      password: '12345678',
      telefono: '+57 3134938390',
      ciudad: 'Bogotá',
      fotoPerfilPng: 'assets/perfil.jpg',
      aceptoTerminos: true,
    ),
    RegisteredUser(
      id: 'u-2',
      role: UserRole.panaderia,
      nombre: 'Aleja Parra',
      email: 'panaderia@bakego.co',
      password: '12345678',
      telefono: '+57 3134938390',
      ciudad: 'Bogotá',
      nombrePanaderia: 'Dulce Tentación',
      fotoPerfilPng: 'assets/perfil.jpg',
      aceptoTerminos: true,
    ),
    RegisteredUser(
      id: 'u-3',
      role: UserRole.repartidor,
      nombre: 'Willian Gualteros',
      email: 'repartidor@bakego.co',
      password: '',
      telefono: '+57 3134938390',
      ciudad: 'Bogotá',
      tipoVehiculo: 'Motocicleta',
      placa: 'ABC-12D',
      colorVehiculo: 'Negro',
      modeloVehiculo: '2024',
      fotoPerfilPng: 'assets/perfil.jpg',
      aceptoTerminos: true,
    ),
    RegisteredUser(
      id: 'u-4',
      role: UserRole.administrador,
      nombre: 'Alejandra Parra',
      email: 'admin@bakego.co',
      password: '12345678',
      telefono: '+57 3134938390',
      ciudad: 'Bogotá',
      fotoPerfilPng: 'assets/perfil.jpg',
      aceptoTerminos: true,
    ),
  ];

  RegisteredUser? currentUser;

  final List<String> direccionesCliente = [
    'Calle 85 # 14-20, Apto 402, Bogotá',
    'Carrera 11 # 93-52, Bogotá',
  ];
  String direccionActiva = 'Calle 85 # 14-20, Apto 402, Bogotá';
  String direccionTrabajo = 'Carrera 7 # 71-21, Oficina 501, Bogotá';
  int cuponDescuentoDisponible = 5000;
  int cuponEnvioDisponible = 3000;

  final List<String> mensajesApp = [
    '¡Bienvenido a BAKE GO! Tienes \$5.000 COP de cupón en tu próximo pedido.',
    'Pan recién horneado cada hora en las panaderías de tu barrio.',
    'Envío con descuento disponible en panaderías cercanas.',
  ];

  final List<BakeryShop> bakeries = const [
    BakeryShop(
      id: 'b-1',
      nombre: 'Hornitos',
      distanciaTexto: 'A 0,8 km de ti',
      telefonoColombia: '+57 601 555 0102',
      direccion: 'Cra 13 # 60-45, Bogotá',
      calificacion: 4.9,
      assetImage: 'assets/hornitos.jpg',
      zonaTarifaMultiplicador: 1.25,
    ),
    BakeryShop(
      id: 'b-2',
      nombre: 'CHIPRE',
      distanciaTexto: 'A 1,2 km de ti',
      telefonoColombia: '+57 601 555 0145',
      direccion: 'Calle 72 # 10-34, Bogotá',
      calificacion: 4.8,
      assetImage: 'assets/chipre.jpg',
      zonaTarifaMultiplicador: 1.10,
    ),
    BakeryShop(
      id: 'b-3',
      nombre: 'La Gran Cosecha',
      distanciaTexto: 'A 1,6 km de ti',
      telefonoColombia: '+57 604 555 0168',
      direccion: 'Cra 43B # 11-20, Medellín',
      calificacion: 4.7,
      assetImage: 'assets/cosecha.jpg',
      zonaTarifaMultiplicador: 1.35,
    ),
  ];

  final List<ProductItem> products = [
    const ProductItem(
      id: 'p-1',
      nombre: 'Croissant de mantequilla',
      panaderia: 'Hornitos',
      categoria: 'Panes',
      etiquetaEspecial: 'Promoción',
      precioCop: 12000,
      precioAnteriorCop: 15000,
      stock: 24,
      esFavorito: true,
      assetImage: 'assets/croissant.jpg',
    ),
    const ProductItem(
      id: 'p-2',
      nombre: 'Pan rústico de masa madre',
      panaderia: 'Chipre',
      categoria: 'Panes',
      etiquetaEspecial: 'Favorito',
      precioCop: 20000,
      precioAnteriorCop: 24000,
      stock: 15,
      esFavorito: true,
      assetImage: 'assets/masa_madre.jpg',
    ),
    const ProductItem(
      id: 'p-3',
      nombre: 'Tarta de frutos rojos',
      panaderia: 'Chipre',
      categoria: 'Pasteles',
      etiquetaEspecial: 'Promociones por temporada',
      precioCop: 68000,
      precioAnteriorCop: 82000,
      stock: 8,
      esFavorito: true,
      assetImage: 'assets/tarta_frutos_rojos.jpg',
    ),
    const ProductItem(
      id: 'p-4',
      nombre: 'Rollos de canela',
      panaderia: 'La Gran Cosecha',
      categoria: 'Postres',
      etiquetaEspecial: 'Ofertas especiales',
      precioCop: 14000,
      precioAnteriorCop: 17000,
      stock: 0,
      sinReponer: true,
      esFavorito: true,
      assetImage: 'assets/rollos_de_canela.jpg',
    ),
    const ProductItem(
      id: 'p-5',
      nombre: 'Galletas chips de chocolate',
      panaderia: 'Hornitos',
      categoria: 'Galletas',
      etiquetaEspecial: 'Favorito',
      precioCop: 9500,
      precioAnteriorCop: 11500,
      stock: 30,
      esFavorito: true,
      assetImage: 'assets/galletas_chocolate.jpg',
    ),
    const ProductItem(
      id: 'p-6',
      nombre: 'Chocolate caliente artesanal',
      panaderia: 'La Gran Cosecha',
      categoria: 'Bebidas',
      etiquetaEspecial: 'Promoción',
      precioCop: 8500,
      stock: 25,
      esFavorito: false,
      assetImage: 'assets/chocolate.jpg',
    ),
  ];

  final List<IngredientStock> ingredientes = [
    IngredientStock(nombre: 'Harina de trigo', cantidadActualKg: 4.0, minimoAlertaKg: 5.0),
    IngredientStock(nombre: 'Mantequilla artesanal', cantidadActualKg: 12.5, minimoAlertaKg: 4.0),
    IngredientStock(nombre: 'Levadura fresca', cantidadActualKg: 2.2, minimoAlertaKg: 2.5),
  ];

  final List<ClientRecord> clientesPanaderia = [
    ClientRecord(nombre: 'Laura Gómez', antiguedad: '8 meses', pedidosRealizados: 19, descuentoAsignado: '10%'),
    ClientRecord(nombre: 'Andrés Mendoza', antiguedad: '3 meses', pedidosRealizados: 6, descuentoAsignado: '5%'),
  ];

  final List<ReviewItem> reviews = [
    const ReviewItem(
      id: 'r-1',
      autor: 'María López',
      tipo: 'Por panadería',
      objetivo: 'Hornitos',
      estrellas: 5,
      comentario: 'El pan llegó todavía tibio. La masa madre tiene un sabor increíble y la entrega fue muy puntual.',
      fecha: '23/11/2026',
    ),
  ];

  final int metaVentaDiaria = 250000;
  final Map<String, int> ventasSemanalesCop = const {
    'Lun': 320000,
    'Mar': 185000,
    'Mié': 290000,
    'Jue': 160000,
    'Vie': 410000,
    'Sáb': 465000,
    'Dom': 210000,
  };

  final List<CartLine> cart = [];
  final List<BakeOrder> orders = [];
  BakeOrder? activeOrder;

  BakeOrder? _findOrderById(String orderId) {
    for (final o in orders) {
      if (o.id == orderId) return o;
    }
    return null;
  }

  int get cartTotalUnits => cart.fold(0, (acc, line) => acc + line.cantidad);
  int get cartSubtotal => cart.fold(0, (acc, line) => acc + line.subtotal);

  void addToCart(ProductItem product) {
    final idx = cart.indexWhere((e) => e.product.id == product.id);
    if (idx >= 0) {
      cart[idx].cantidad++;
    } else {
      cart.add(CartLine(product: product, cantidad: 1));
    }
    pushNotification('Carrito actualizado', 'Agregaste ${product.nombre} a tu carrito.');
    notifyListeners();
  }

  void incrementCart(String productId) {
    final idx = cart.indexWhere((e) => e.product.id == productId);
    if (idx >= 0) {
      cart[idx].cantidad++;
      notifyListeners();
    }
  }

  void decrementCart(String productId) {
    final idx = cart.indexWhere((e) => e.product.id == productId);
    if (idx >= 0) {
      if (cart[idx].cantidad > 1) {
        cart[idx].cantidad--;
      } else {
        cart.removeAt(idx);
      }
      notifyListeners();
    }
  }

  void setNotificacionesConsent(bool accepted) {
    notificacionesAceptadas = accepted;
    if (accepted) {
      pushNotification('Notificaciones activadas', 'Recibirás alertas de ofertas, pedidos y estado de entrega.');
    }
    notifyListeners();
  }

  void pushNotification(String titulo, String mensaje) {
    if (!notificacionesAceptadas) return;
    notificaciones.insert(
      0,
      AppNotification(
        id: 'n-${DateTime.now().microsecondsSinceEpoch}',
        titulo: titulo,
        mensaje: mensaje,
        hora: DateTime.now(),
      ),
    );
  }

  String? loginStrict({
    required UserRole role,
    required String email,
    required String password,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    RegisteredUser? found;
    for (final u in registeredUsers) {
      if (u.email.toLowerCase() == cleanEmail) {
        found = u;
        break;
      }
    }
    if (found == null) {
      return 'Este correo no está registrado en BAKE GO. Debes registrarte primero.';
    }
    if (!found.activo) {
      return 'Esta cuenta está inactiva. Contacta al administrador.';
    }
    if (found.role != role) {
      return 'El usuario existe, pero no está registrado como ${role.name}.';
    }
    if (found.password != password || !found.datosCompletosYValidos) {
      return 'Credenciales incorrectas o datos incompletos. Verifica tu información.';
    }
    currentUser = found;
    pushNotification('Sesión iniciada', 'Bienvenido a BAKE GO, ${found.nombre}.');
    notifyListeners();
    return null;
  }

  String? registerStrict(RegisteredUser newUser) {
    final cleanEmail = newUser.email.trim().toLowerCase();
    if (newUser.role == UserRole.administrador && !authorizedAdminEmails.contains(cleanEmail)) {
      return 'Este correo no está autorizado para registrarse como Administrador.';
    }
    final exists = registeredUsers.any((u) => u.email.toLowerCase() == cleanEmail);
    if (exists) {
      return 'Ya existe un usuario registrado con ese correo electrónico.';
    }
    if (!newUser.datosCompletosYValidos) {
      return 'Verifica que todos los campos obligatorios y términos estén completos.';
    }
    registeredUsers.add(newUser);
    currentUser = newUser;
    pushNotification('Registro exitoso', 'Cuenta creada para ${newUser.nombre}.');
    notifyListeners();
    return null;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  BakeOrder createAndPayOrder({
    required String metodoPago,
    bool aplicarCuponAhorro = true,
    bool aplicarCuponEnvio = true,
  }) {
    final subtotal = cartSubtotal;
    const tarifaPedido = 2500;
    const tarifaEntrega = 6000;
    final descAhorro = aplicarCuponAhorro ? cuponDescuentoDisponible : 0;
    final descEnvio = aplicarCuponEnvio ? cuponEnvioDisponible : 0;
    final pin = (1000 + Random().nextInt(9000)).toString();

    final order = BakeOrder(
      id: 'BG-${1050 + orders.length}',
      clienteNombre: currentUser?.nombre ?? 'Cliente Invitado',
      panaderiaNombre: cart.isNotEmpty ? cart.first.product.panaderia : 'Horno de la Abuela',
      direccionEntrega: direccionActiva,
      items: cart.map((e) => CartLine(product: e.product, cantidad: e.cantidad)).toList(),
      subtotalArticulos: subtotal,
      tarifaPedido: tarifaPedido,
      cuponAhorro: descAhorro,
      tarifaEntrega: tarifaEntrega,
      cuponEntrega: descEnvio,
      metodoPago: metodoPago,
      pinEntrega: pin,
      esCercano: true,
      aceptadoEn: DateTime.now(),
      stage: OrderStage.recibidoConfirmado,
    );

    orders.insert(0, order);
    activeOrder = order;
    cart.clear();
    pushNotification('Pedido #${order.id} confirmado', 'PIN de entrega: ${order.pinEntrega}');
    notifyListeners();
    return order;
  }

  String? assignCourierToOrder(String orderId, String courierName) {
    final target = _findOrderById(orderId);
    if (target == null) return 'No se encontró el pedido #$orderId.';
    if (target.cancelado) return 'El pedido #$orderId fue cancelado.';

    final activeCourierOrders = orders
        .where((o) => o.repartidorNombre == courierName && !o.cancelado && o.stage != OrderStage.entregado)
        .toList();

    if (!target.esCercano) {
      return 'Solo puedes aceptar pedidos cercanos a tu ubicación actual.';
    }
    if (activeCourierOrders.length >= 3) {
      return 'Límite alcanzado: máximo 3 pedidos cercanos al mismo tiempo.';
    }
    target.repartidorNombre = courierName;
    target.aceptadoEn = DateTime.now();
    target.stage = OrderStage.asignadoEnCamino;
    pushNotification('Repartidor asignado', '$courierName tomó el pedido #${target.id}.');
    notifyListeners();
    return null;
  }

  String cancelOrderWithRule(String orderId, {required bool porRepartidor}) {
    final order = _findOrderById(orderId);
    if (order == null) return 'No se encontró el pedido #$orderId.';
    final elapsedSeconds = DateTime.now().difference(order.aceptadoEn).inSeconds;
    order.cancelado = true;
    if (elapsedSeconds > 120) {
      order.motivoMulta = porRepartidor
          ? 'Cancelación tras 2 min por repartidor: multa de \$4.000 COP.'
          : 'Cancelación tras 2 min por cliente: multa de \$4.000 COP.';
    } else {
      order.motivoMulta = 'Cancelado dentro de los 2 minutos sin multa.';
    }
    notifyListeners();
    return order.motivoMulta!;
  }

  bool completeDeliveryWithPin(String orderId, String enteredPin) {
    final order = _findOrderById(orderId);
    if (order == null) return false;
    if (order.pinEntrega == enteredPin.trim()) {
      order.stage = OrderStage.entregado;
      order.minutosRestantes = 0;
      pushNotification('Pedido entregado', 'El pedido #${order.id} fue entregado con éxito.');
      notifyListeners();
      return true;
    }
    return false;
  }

  void updateBakeryOrderStage(String orderId, OrderStage newStage) {
    final order = _findOrderById(orderId);
    if (order == null) return;
    if (newStage == OrderStage.recibidoConfirmado ||
        newStage == OrderStage.preparando ||
        newStage == OrderStage.asignadoEnCamino) {
      order.stage = newStage;
      final label = switch (newStage) {
        OrderStage.recibidoConfirmado => 'Pedido recibido',
        OrderStage.preparando => 'Preparando pedido',
        OrderStage.asignadoEnCamino => 'Entregado al repartidor',
        OrderStage.entregado => 'Entregado',
      };
      pushNotification('Estado del pedido #${order.id}', 'Actualizado por panadería: $label');
      notifyListeners();
    }
  }

  void checkIngredientsAndNotify() {
    for (final ing in ingredientes) {
      if (ing.estaAgotado) {
        pushNotification(
          'Alerta de inventario',
          '${ing.nombre} está por agotarse o agotado (${ing.cantidadActualKg} kg).',
        );
      }
    }
    notifyListeners();
  }

  void addReview(ReviewItem item) {
    reviews.insert(0, item);
    notifyListeners();
  }
}