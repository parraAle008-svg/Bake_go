import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/bake_store.dart';
import '../theme/bake_theme.dart';

class AdminScreen extends StatefulWidget {
  final BakeStore store;
  const AdminScreen({super.key, required this.store});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  String _search = '';
  UserRole? _roleFilter;

  @override
  Widget build(BuildContext context) {
    final users = widget.store.registeredUsers;
    final activos = users.where((u) => u.activo).length;
    final inactivos = users.where((u) => !u.activo).length;
    final admins = users.where((u) => u.role == UserRole.administrador).length;

    final filtered = users.where((u) {
      final matchRole = _roleFilter == null || u.role == _roleFilter;
      final matchText = _search.trim().isEmpty ||
          u.nombre.toLowerCase().contains(_search.toLowerCase()) ||
          u.email.toLowerCase().contains(_search.toLowerCase());
      return matchRole && matchText;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Administrador — Gestión de Usuarios')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Gestión de usuarios', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('Administra los usuarios registrados por categoría en BAKE GO.', style: TextStyle(color: BakeColors.textoSecundario)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _statCard('${users.length}', 'Usuarios registrados', BakeColors.arenaSuave),
                _statCard('$activos', 'Usuarios activos', const Color(0xFFDDF3E4)),
                _statCard('$inactivos', 'Usuarios inactivos', const Color(0xFFFFE7C2)),
                _statCard('$admins', 'Administradores', const Color(0xFFE0E0E0)),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              color: BakeColors.cremaTarjeta,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        SizedBox(
                          width: 240,
                          child: TextField(
                            onChanged: (v) => setState(() => _search = v),
                            decoration: const InputDecoration(isDense: true, hintText: 'Buscar usuario...', prefixIcon: Icon(Icons.search)),
                          ),
                        ),
                        DropdownButton<UserRole?>(
                          value: _roleFilter,
                          hint: const Text('Todos los roles'),
                          items: const [
                            DropdownMenuItem(value: null, child: Text('Todos los roles')),
                            DropdownMenuItem(value: UserRole.cliente, child: Text('Cliente')),
                            DropdownMenuItem(value: UserRole.panaderia, child: Text('Panadería')),
                            DropdownMenuItem(value: UserRole.repartidor, child: Text('Repartidor')),
                            DropdownMenuItem(value: UserRole.administrador, child: Text('Administrador')),
                          ],
                          onChanged: (v) => setState(() => _roleFilter = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Usuario')),
                          DataColumn(label: Text('Correo electrónico')),
                          DataColumn(label: Text('Rol')),
                          DataColumn(label: Text('Estado')),
                          DataColumn(label: Text('Fecha de registro')),
                          DataColumn(label: Text('Acciones')),
                        ],
                        rows: filtered.map((u) {
                          return DataRow(
                            cells: [
                              DataCell(Text(u.nombre)),
                              DataCell(Text(u.email)),
                              DataCell(Text(u.role.name)),
                              DataCell(
                                Text(
                                  u.activo ? 'Activo' : 'Inactivo',
                                  style: TextStyle(color: u.activo ? BakeColors.exito : BakeColors.alerta, fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataCell(Text(u.fechaRegistro)),
                              DataCell(
                                IconButton(
                                  icon: Icon(u.activo ? Icons.block : Icons.check_circle),
                                  tooltip: u.activo ? 'Desactivar' : 'Activar',
                                  onPressed: () => setState(() => u.activo = !u.activo),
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
        ),
      ),
    );
  }

  Widget _statCard(String count, String label, Color badgeColor) {
    return Container(
      width: 190,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BakeColors.cremaTarjeta,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BakeColors.arenaSuave),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(10)),
            alignment: Alignment.center,
            child: const Icon(Icons.group, size: 20, color: BakeColors.espresso),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(count, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(fontSize: 11, color: BakeColors.textoSecundario)),
            ],
          ),
        ],
      ),
    );
  }
}