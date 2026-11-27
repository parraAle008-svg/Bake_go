import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/bake_theme.dart';
import 'interactive_media.dart';

class NearbyBakeriesMapSection extends StatefulWidget {
  final List<BakeryShop> bakeries;
  const NearbyBakeriesMapSection({super.key, required this.bakeries});

  @override
  State<NearbyBakeriesMapSection> createState() => _NearbyBakeriesMapSectionState();
}

class _NearbyBakeriesMapSectionState extends State<NearbyBakeriesMapSection> {
  String _query = '';
  int _selectedIndex = 0;
  double _zoom = 1.0;

  static const List<Offset> _pinFractions = [
    Offset(0.32, 0.36),
    Offset(0.58, 0.28),
    Offset(0.46, 0.62),
    Offset(0.72, 0.54),
    Offset(0.24, 0.68),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = widget.bakeries.where((b) {
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return b.nombre.toLowerCase().contains(q) || b.direccion.toLowerCase().contains(q);
    }).toList();

    final listItems = filtered.isEmpty ? widget.bakeries : filtered;
    final safeIdx = _selectedIndex.clamp(0, listItems.length - 1);
    final selectedBakery = listItems[safeIdx];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;

        final leftListPanel = Container(
          decoration: BoxDecoration(
            color: BakeColors.cremaTarjeta,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: BakeColors.arenaSuave),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                onChanged: (v) => setState(() {
                  _query = v;
                  _selectedIndex = 0;
                }),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Buscar por nombre o dirección...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  filled: true,
                  fillColor: BakeColors.cremaFondo,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Mostrando 1 a ${listItems.length} de ${widget.bakeries.length} panaderías',
                style: const TextStyle(color: BakeColors.textoSecundario, fontSize: 12),
              ),
              const SizedBox(height: 10),
              ...List.generate(listItems.length, (i) {
                final b = listItems[i];
                final isSelected = i == safeIdx;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InteractiveHoverCard(
                    onTap: () => setState(() => _selectedIndex = i),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected ? BakeColors.arenaSuave.withValues(alpha: 0.55) : BakeColors.cremaFondo,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? BakeColors.caramelo : BakeColors.arenaSuave,
                          width: isSelected ? 1.6 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          TapScaleImage(
                            assetPath: b.assetImage,
                            width: 68,
                            height: 68,
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => setState(() => _selectedIndex = i),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        b.nombre,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      b.distanciaTexto.replaceFirst('A ', ''),
                                      style: const TextStyle(color: BakeColors.caramelo, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  b.direccion,
                                  style: const TextStyle(color: BakeColors.textoSecundario, fontSize: 11),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      '★ ${b.calificacion.toStringAsFixed(1)}',
                                      style: const TextStyle(color: BakeColors.trigoDorado, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text('15 min', style: TextStyle(color: BakeColors.textoSecundario, fontSize: 11)),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE3F5E8),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Abierto',
                                        style: TextStyle(color: BakeColors.exito, fontSize: 11, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.chevron_right, size: 18, color: BakeColors.textoSecundario),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );

        final rightMapPanel = SizedBox(
          height: isWide ? 470 : 380,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Container(
                  color: const Color(0xFFF3ECE0),
                  child: Stack(
                    children: [
                      CustomPaint(
                        size: Size.infinite,
                        painter: _StreetsPainter(zoom: _zoom),
                      ),
                      Center(
                        child: Container(
                          width: 210 * _zoom,
                          height: 210 * _zoom,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: BakeColors.caramelo.withValues(alpha: 0.12),
                            border: Border.all(color: BakeColors.caramelo.withValues(alpha: 0.45), width: 1.5),
                          ),
                        ),
                      ),
                      const Positioned(
                        left: 110,
                        top: 165,
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.blue,
                              child: Icon(Icons.my_location, size: 14, color: Colors.white),
                            ),
                            Text('Tú', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      ...List.generate(listItems.length, (i) {
                        final pos = _pinFractions[i % _pinFractions.length];
                        final active = i == safeIdx;
                        return Positioned(
                          left: (constraints.maxWidth * (isWide ? 0.48 : 0.72)) * pos.dx,
                          top: (isWide ? 420 : 330) * pos.dy,
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedIndex = i),
                            child: AnimatedScale(
                              scale: active ? 1.2 * _zoom : 1.0 * _zoom,
                              duration: const Duration(milliseconds: 150),
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: active ? BakeColors.espresso : BakeColors.caramelo,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      listItems[i].nombre,
                                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Icon(
                                    Icons.location_on,
                                    size: active ? 34 : 28,
                                    color: active ? BakeColors.espresso : BakeColors.caramelo,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: BakeColors.cremaTarjeta.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: BakeColors.arenaSuave),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _LegendRow(color: Colors.blue, label: 'Tu ubicación'),
                        SizedBox(height: 4),
                        _LegendRow(color: BakeColors.caramelo, label: 'Panadería'),
                        SizedBox(height: 4),
                        _LegendRow(color: BakeColors.trigoDorado, label: 'Área de búsqueda'),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 14,
                  right: 12,
                  child: Column(
                    children: [
                      _MapControlButton(
                        icon: Icons.add,
                        onTap: () => setState(() => _zoom = (_zoom + 0.15).clamp(0.8, 1.45)),
                      ),
                      const SizedBox(height: 6),
                      _MapControlButton(
                        icon: Icons.remove,
                        onTap: () => setState(() => _zoom = (_zoom - 0.15).clamp(0.8, 1.45)),
                      ),
                      const SizedBox(height: 6),
                      _MapControlButton(
                        icon: Icons.center_focus_strong,
                        onTap: () => setState(() {
                          _zoom = 1.0;
                          _selectedIndex = 0;
                        }),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 14,
                  left: 12,
                  right: 66,
                  child: InteractiveHoverCard(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: BakeColors.cremaTarjeta.withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: BakeColors.arenaSuave),
                      ),
                      child: Row(
                        children: [
                          TapScaleImage(
                            assetPath: selectedBakery.assetImage,
                            width: 64,
                            height: 64,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(selectedBakery.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                Text(selectedBakery.direccion, style: const TextStyle(fontSize: 12, color: BakeColors.textoSecundario)),
                                const SizedBox(height: 4),
                                Text(
                                  '★ ${selectedBakery.calificacion.toStringAsFixed(1)} • Tiempo est. 15 min • Lun-Dom 6:00 am - 9:00 pm',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 350, child: leftListPanel),
              const SizedBox(width: 16),
              Expanded(child: rightMapPanel),
            ],
          );
        }

        return Column(
          children: [
            leftListPanel,
            const SizedBox(height: 14),
            rightMapPanel,
          ],
        );
      },
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendRow({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(radius: 5, backgroundColor: color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class _MapControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MapControlButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BakeColors.cremaTarjeta,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(width: 34, height: 34, child: Icon(icon, size: 18, color: BakeColors.espresso)),
      ),
    );
  }
}

class _StreetsPainter extends CustomPainter {
  final double zoom;
  _StreetsPainter({required this.zoom});

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 6 * zoom;
    final avenuePaint = Paint()
      ..color = const Color(0xFFFFE082).withValues(alpha: 0.75)
      ..strokeWidth = 9 * zoom;

    canvas.drawLine(Offset(0, size.height * 0.28), Offset(size.width, size.height * 0.34), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.62), Offset(size.width, size.height * 0.56), roadPaint);
    canvas.drawLine(Offset(size.width * 0.30, 0), Offset(size.width * 0.35, size.height), avenuePaint);
    canvas.drawLine(Offset(size.width * 0.66, 0), Offset(size.width * 0.60, size.height), roadPaint);
  }

  @override
  bool shouldRepaint(covariant _StreetsPainter oldDelegate) => oldDelegate.zoom != zoom;
}