import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/bake_store.dart';
import '../theme/bake_theme.dart';
import '../widgets/interactive_media.dart';

class AuthScreen extends StatefulWidget {
  final BakeStore store;
  const AuthScreen({super.key, required this.store});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isRegister = false;
  UserRole _role = UserRole.cliente;

  final _nameCtrl = TextEditingController();
  final _bakeryNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _selectedCity = BakeStore.colombianCities.first;

  String _selectedVehicle = BakeStore.vehicleTypes.first;
  final _customVehicleCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _colorCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();

  bool _aceptoTerminos = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bakeryNameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _phoneCtrl.dispose();
    _customVehicleCtrl.dispose();
    _plateCtrl.dispose();
    _colorCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  String _resolvedVehicleType() {
    if (_selectedVehicle == 'Otro') {
      return _customVehicleCtrl.text.trim();
    }
    return _selectedVehicle;
  }

  void _openForgotPasswordDialog() {
    final recoveryCtrl = TextEditingController(text: _emailCtrl.text.trim());
    showDialog(
      context: context,
      builder: (ctx) => BlurredModalBackdrop(
        child: AlertDialog(
          backgroundColor: BakeColors.cremaTarjeta,
          title: const Text('Recuperar contraseña'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Ingresa el correo de tu cuenta para enviarte instrucciones de restablecimiento.',
                style: TextStyle(fontSize: 13, color: BakeColors.textoSecundario),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: recoveryCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: _fieldDecoration(hintText: 'nombre@correo.com'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B3515),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final email = recoveryCtrl.text.trim();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      email.isEmpty
                          ? 'Revisa tu correo electrónico para restablecer tu contraseña.'
                          : 'Se enviaron instrucciones a $email.',
                    ),
                  ),
                );
              },
              child: const Text('Enviar enlace'),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_isRegister) {
      if (!_aceptoTerminos) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Debes aceptar los términos y condiciones para ingresar.')),
        );
        return;
      }

      final err = widget.store.loginStrict(
        role: _role,
        email: _emailCtrl.text,
        password: _passCtrl.text,
      );
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
        return;
      }
      Navigator.pop(context);
      return;
    }

    if (_passCtrl.text != _confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden.')),
      );
      return;
    }

    final vehicleValue = _resolvedVehicleType();
    if (_role == UserRole.repartidor && vehicleValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe el tipo de vehículo.')),
      );
      return;
    }

    final newUser = RegisteredUser(
      id: 'u-${DateTime.now().millisecondsSinceEpoch}',
      role: _role,
      nombre: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
      telefono: _phoneCtrl.text.trim(),
      ciudad: _selectedCity,
      nombrePanaderia: _role == UserRole.panaderia ? _bakeryNameCtrl.text.trim() : null,
      tipoVehiculo: _role == UserRole.repartidor ? vehicleValue : null,
      placa: _role == UserRole.repartidor ? _plateCtrl.text.trim() : null,
      colorVehiculo: _role == UserRole.repartidor ? _colorCtrl.text.trim() : null,
      modeloVehiculo: _role == UserRole.repartidor ? _modelCtrl.text.trim() : null,
      fotoPerfilPng: 'assets/perfil.jpg',
      aceptoTerminos: _aceptoTerminos,
    );

    final err = widget.store.registerStrict(newUser);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    Navigator.pop(context);
  }

  InputDecoration _fieldDecoration({required String hintText, Widget? prefixIcon}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFF9E948E), fontSize: 13),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2DCD4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF6B3515), width: 1.5),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: BakeColors.textoOscuro,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _forgotPasswordLink() {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: _openForgotPasswordDialog,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            '¿Olvidaste tu contraseña?',
            style: TextStyle(
              fontSize: 11.5,
              color: Color(0xFF8C4A1B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeTab(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? const Color(0xFF6B3515) : const Color(0xFFE8E2D9),
                width: active ? 2 : 1,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? const Color(0xFF6B3515) : const Color(0xFF7D736B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _socialCircle(IconData icon) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFFF3EFE8),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE2DCD4)),
      ),
      child: Icon(icon, size: 16, color: const Color(0xFF4A3D35)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicleOptions = [...BakeStore.vehicleTypes, 'Otro'];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlurredModalBackdrop(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                color: const Color(0xFFFCF9F4),
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          icon: const Icon(Icons.close, size: 20, color: Color(0xFF5A4E46)),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Column(
                        children: [
                          TapScaleImage(
                            assetPath: 'assets/logo.png',
                            width: 54,
                            height: 54,
                            borderRadius: BorderRadius.circular(27),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'BAKE GO',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: BakeColors.textoOscuro,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isRegister
                                ? 'Crea tu cuenta y disfruta sabores cercanos.'
                                : 'Qué alegría volver a verte.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: BakeColors.textoSecundario,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _modeTab('Iniciar Sesión', !_isRegister, () => setState(() => _isRegister = false)),
                          _modeTab('Registrarse', _isRegister, () => setState(() => _isRegister = true)),
                        ],
                      ),
                      _fieldLabel('¿Qué tipo de usuario eres?'),
                      DropdownButtonFormField<UserRole>(
                        initialValue: _role,
                        decoration: _fieldDecoration(hintText: 'Selecciona tu rol'),
                        items: const [
                          DropdownMenuItem(value: UserRole.cliente, child: Text('Cliente')),
                          DropdownMenuItem(value: UserRole.panaderia, child: Text('Panadería')),
                          DropdownMenuItem(value: UserRole.repartidor, child: Text('Repartidor')),
                          DropdownMenuItem(value: UserRole.administrador, child: Text('Administrador')),
                        ],
                        onChanged: (v) => setState(() => _role = v ?? UserRole.cliente),
                      ),
                      if (_role == UserRole.administrador)
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Text(
                            'Solo correos autorizados (admin@bakego.co, gerencia@bakego.co, director@bakego.co).',
                            style: TextStyle(color: Color(0xFF8C4A1B), fontSize: 11),
                          ),
                        ),
                      if (_isRegister) ...[
                        _fieldLabel('Nombre completo'),
                        TextField(
                          controller: _nameCtrl,
                          decoration: _fieldDecoration(hintText: 'Escribe tu nombre'),
                        ),
                        if (_role == UserRole.panaderia) ...[
                          _fieldLabel('Nombre de la panadería'),
                          TextField(
                            controller: _bakeryNameCtrl,
                            decoration: _fieldDecoration(hintText: 'Ej. Horno de la Abuela'),
                          ),
                        ],
                        _fieldLabel('Número de teléfono'),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: _fieldDecoration(hintText: '+57 300 000 0000'),
                        ),
                        _fieldLabel('Ciudad'),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCity,
                          decoration: _fieldDecoration(hintText: 'Selecciona tu ciudad'),
                          items: BakeStore.colombianCities
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedCity = v ?? BakeStore.colombianCities.first),
                        ),
                      ],
                      _fieldLabel('Correo electrónico'),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _fieldDecoration(hintText: 'nombre@correo.com'),
                      ),
                      _fieldLabel('Contraseña'),
                      TextField(
                        controller: _passCtrl,
                        obscureText: true,
                        decoration: _fieldDecoration(hintText: 'Mínimo 8 caracteres'),
                      ),
                      _forgotPasswordLink(),
                      if (_isRegister) ...[
                        _fieldLabel('Confirmar contraseña'),
                        TextField(
                          controller: _confirmPassCtrl,
                          obscureText: true,
                          decoration: _fieldDecoration(hintText: 'Repite tu contraseña'),
                        ),
                      ],
                      if (_isRegister && _role == UserRole.repartidor) ...[
                        const SizedBox(height: 14),
                        const Text(
                          'Datos del vehículo del repartidor',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: BakeColors.textoOscuro,
                          ),
                        ),
                        _fieldLabel('Tipo de vehículo'),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedVehicle,
                          decoration: _fieldDecoration(hintText: 'Selecciona vehículo'),
                          items: vehicleOptions
                              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedVehicle = v ?? BakeStore.vehicleTypes.first),
                        ),
                        if (_selectedVehicle == 'Otro') ...[
                          _fieldLabel('Escribe el tipo de vehículo'),
                          TextField(
                            controller: _customVehicleCtrl,
                            decoration: _fieldDecoration(hintText: 'Ej. Bicicleta eléctrica, patineta...'),
                          ),
                        ],
                        _fieldLabel('Placa'),
                        TextField(
                          controller: _plateCtrl,
                          decoration: _fieldDecoration(hintText: 'Ej. ABC-12D'),
                        ),
                        _fieldLabel('Color'),
                        TextField(
                          controller: _colorCtrl,
                          decoration: _fieldDecoration(hintText: 'Ej. Negro'),
                        ),
                        _fieldLabel('Modelo'),
                        TextField(
                          controller: _modelCtrl,
                          decoration: _fieldDecoration(hintText: 'Ej. 2024'),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Checkbox(
                            value: _aceptoTerminos,
                            activeColor: const Color(0xFF6B3515),
                            onChanged: (v) => setState(() => _aceptoTerminos = v ?? false),
                          ),
                          const Expanded(
                            child: Text(
                              'Acepto términos y condiciones',
                              style: TextStyle(fontSize: 12.5, color: BakeColors.textoOscuro),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6B3515),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: _submit,
                          child: Text(
                            _isRegister ? 'Crear mi cuenta' : 'Iniciar Sesión',
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Visita nuestras redes sociales',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11.5, color: BakeColors.textoSecundario),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _socialCircle(Icons.music_note),
                          const SizedBox(width: 10),
                          _socialCircle(Icons.camera_alt_outlined),
                          const SizedBox(width: 10),
                          _socialCircle(Icons.facebook),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}