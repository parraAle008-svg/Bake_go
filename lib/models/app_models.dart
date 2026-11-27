enum UserRole { cliente, panaderia, repartidor, administrador }

enum OrderStage {
  recibidoConfirmado,
  preparando,
  asignadoEnCamino,
  entregado,
}

class RegisteredUser {
  final String id;
  final UserRole role;
  final String nombre;
  final String email;
  final String password;
  final String telefono;
  final String ciudad;
  final String? nombrePanaderia;
  final String? tipoVehiculo;
  final String? placa;
  final String? colorVehiculo;
  final String? modeloVehiculo;
  final String? fotoPerfilPng;
  final String? documentoPng;
  final String? licenciaPng;
  final String? soatPng;
  final String? tarjetaPropiedadPng;
  final bool aceptoTerminos;
  bool activo;
  final String fechaRegistro;

  RegisteredUser({
    required this.id,
    required this.role,
    required this.nombre,
    required this.email,
    required this.password,
    required this.telefono,
    required this.ciudad,
    this.nombrePanaderia,
    this.tipoVehiculo,
    this.placa,
    this.colorVehiculo,
    this.modeloVehiculo,
    this.fotoPerfilPng,
    this.documentoPng,
    this.licenciaPng,
    this.soatPng,
    this.tarjetaPropiedadPng,
    required this.aceptoTerminos,
    this.activo = true,
    this.fechaRegistro = '26/11/2026',
  });

  static bool _isPng(String? file) =>
      file != null && file.trim().toLowerCase().endsWith('.png');

  bool get datosCompletosYValidos {
    if (!aceptoTerminos) return false;
    if (nombre.trim().isEmpty ||
        email.trim().isEmpty ||
        password.length < 6 ||
        telefono.trim().isEmpty ||
        ciudad.trim().isEmpty) {
      return false;
    }
    if (role == UserRole.panaderia) {
      return (nombrePanaderia ?? '').trim().isNotEmpty;
    }
    if (role == UserRole.repartidor) {
      return (tipoVehiculo ?? '').trim().isNotEmpty &&
          (placa ?? '').trim().isNotEmpty &&
          (colorVehiculo ?? '').trim().isNotEmpty &&
          (modeloVehiculo ?? '').trim().isNotEmpty &&
          _isPng(fotoPerfilPng) &&
          _isPng(documentoPng) &&
          _isPng(licenciaPng) &&
          _isPng(soatPng) &&
          _isPng(tarjetaPropiedadPng);
    }
    return true;
  }
}

class BakeryShop {
  final String id;
  final String nombre;
  final String distanciaTexto;
  final String telefonoColombia;
  final String direccion;
  final double calificacion;
  final String assetImage;
  final double zonaTarifaMultiplicador;

  const BakeryShop({
    required this.id,
    required this.nombre,
    required this.distanciaTexto,
    required this.telefonoColombia,
    required this.direccion,
    required this.calificacion,
    required this.assetImage,
    required this.zonaTarifaMultiplicador,
  });
}

class ProductItem {
  final String id;
  final String nombre;
  final String panaderia;
  final String categoria;
  final String etiquetaEspecial;
  final int precioCop;
  final int? precioAnteriorCop;
  final int stock;
  final bool sinReponer;
  final bool esFavorito;
  final String assetImage;

  const ProductItem({
    required this.id,
    required this.nombre,
    required this.panaderia,
    required this.categoria,
    this.etiquetaEspecial = '',
    required this.precioCop,
    this.precioAnteriorCop,
    required this.stock,
    this.sinReponer = false,
    this.esFavorito = false,
    required this.assetImage,
  });
}

class CartLine {
  final ProductItem product;
  int cantidad;

  CartLine({required this.product, this.cantidad = 1});

  int get subtotal => product.precioCop * cantidad;
}

class ReviewItem {
  final String id;
  final String autor;
  final String tipo;
  final String objetivo;
  final int estrellas;
  final String comentario;
  final String fecha;

  const ReviewItem({
    required this.id,
    required this.autor,
    required this.tipo,
    required this.objetivo,
    required this.estrellas,
    required this.comentario,
    required this.fecha,
  });
}

class BakeOrder {
  final String id;
  final String clienteNombre;
  final String panaderiaNombre;
  final String direccionEntrega;
  final List<CartLine> items;
  final int subtotalArticulos;
  final int tarifaPedido;
  final int cuponAhorro;
  final int tarifaEntrega;
  final int cuponEntrega;
  final String metodoPago;
  final String pinEntrega;
  final bool esCercano;
  DateTime aceptadoEn;
  OrderStage stage;
  String? repartidorNombre;
  int minutosRestantes;
  bool cancelado;
  String? motivoMulta;

  BakeOrder({
    required this.id,
    required this.clienteNombre,
    required this.panaderiaNombre,
    required this.direccionEntrega,
    required this.items,
    required this.subtotalArticulos,
    required this.tarifaPedido,
    required this.cuponAhorro,
    required this.tarifaEntrega,
    required this.cuponEntrega,
    required this.metodoPago,
    required this.pinEntrega,
    this.esCercano = true,
    required this.aceptadoEn,
    this.stage = OrderStage.recibidoConfirmado,
    this.repartidorNombre,
    this.minutosRestantes = 28,
    this.cancelado = false,
    this.motivoMulta,
  });

  int get totalPagar {
    final suma = subtotalArticulos + tarifaPedido + tarifaEntrega - cuponAhorro - cuponEntrega;
    return suma < 0 ? 0 : suma;
  }
}

class IngredientStock {
  final String nombre;
  double cantidadActualKg;
  double minimoAlertaKg;

  IngredientStock({
    required this.nombre,
    required this.cantidadActualKg,
    required this.minimoAlertaKg,
  });

  bool get estaAgotado => cantidadActualKg <= 0 || cantidadActualKg <= minimoAlertaKg;
}

class ClientRecord {
  final String nombre;
  final String antiguedad;
  final int pedidosRealizados;
  String descuentoAsignado;

  ClientRecord({
    required this.nombre,
    required this.antiguedad,
    required this.pedidosRealizados,
    required this.descuentoAsignado,
  });
}

class AppNotification {
  final String id;
  final String titulo;
  final String mensaje;
  final DateTime hora;
  bool leida;

  AppNotification({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.hora,
    this.leida = false,
  });
}