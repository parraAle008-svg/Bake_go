import 'package:flutter/material.dart';
import '../theme/bake_theme.dart';
import 'interactive_media.dart';

class BakeCompactFooter extends StatelessWidget {
  final VoidCallback onNavigateContacto;

  const BakeCompactFooter({super.key, required this.onNavigateContacto});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: BakeColors.espresso,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 32,
            runSpacing: 16,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TapScaleImage(
                    assetPath: 'assets/pan.png',
                    width: 34,
                    height: 34,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'BAKE GO',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Contacto', style: TextStyle(color: BakeColors.trigoDorado, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('hola@bakego.co • +57 601 555 0199', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  InkWell(
                    onTap: onNavigateContacto,
                    child: const Text('Ir a contacto', style: TextStyle(color: Colors.white, fontSize: 12, decoration: TextDecoration.underline)),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('Síguenos', style: TextStyle(color: BakeColors.trigoDorado, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.camera_alt, color: Colors.white70, size: 18),
                      SizedBox(width: 10),
                      Icon(Icons.facebook, color: Colors.white70, size: 18),
                      SizedBox(width: 10),
                      Icon(Icons.play_circle_fill, color: Colors.white70, size: 18),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 22),
          const Text(
            '© 2026 BAKE GO • Todos los derechos reservados • Política de privacidad • Términos y condiciones',
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }
}