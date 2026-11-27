import 'package:flutter/material.dart';
import '../services/bake_store.dart';
import '../theme/bake_theme.dart';
import 'interactive_media.dart';

class BakeTopBar extends StatelessWidget implements PreferredSizeWidget {
  final BakeStore store;
  final VoidCallback onToggleSidebar;
  final ValueChanged<String> onGlobalSearch;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenAuth;
  final VoidCallback onOpenNotifications;
  final VoidCallback? onConfirmLogout;

  const BakeTopBar({
    super.key,
    required this.store,
    required this.onToggleSidebar,
    required this.onGlobalSearch,
    required this.onOpenCart,
    required this.onOpenAuth,
    required this.onOpenNotifications,
    this.onConfirmLogout,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  void _showSearchDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => BlurredModalBackdrop(
        child: AlertDialog(
          backgroundColor: BakeColors.cremaTarjeta,
          title: const Text('Buscar en BAKE GO', style: TextStyle(color: BakeColors.textoOscuro)),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Buscar productos, panaderías...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: BakeColors.caramelo, foregroundColor: Colors.white),
              onPressed: () {
                onGlobalSearch(ctrl.text);
                Navigator.pop(ctx);
              },
              child: const Text('Buscar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = store.currentUser;
    final avatarPath = user?.fotoPerfilPng ?? 'assets/perfil.jpg';

    return AppBar(
      backgroundColor: BakeColors.espresso,
      leading: IconButton(
        icon: const Icon(Icons.menu, color: Colors.white),
        tooltip: 'Mostrar u ocultar barra',
        onPressed: onToggleSidebar,
      ),
      title: Row(
        children: [
          TapScaleImage(
            assetPath: 'assets/logo.png',
            width: 36,
            height: 36,
            borderRadius: BorderRadius.circular(18),
          ),
          const SizedBox(width: 10),
          const Text(
            'BAKE GO',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.1),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Colors.white),
          onPressed: () => _showSearchDialog(context),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_none, color: Colors.white),
          onPressed: onOpenNotifications,
        ),
        Stack(
          alignment: Alignment.topRight,
          children: [
            IconButton(
              icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
              onPressed: onOpenCart,
            ),
            if (store.cartTotalUnits > 0)
              CircleAvatar(
                radius: 9,
                backgroundColor: BakeColors.caramelo,
                child: Text(
                  '${store.cartTotalUnits}',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        const SizedBox(width: 6),
        InkWell(
          onTap: onOpenAuth,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: BakeColors.arenaSuave,
                backgroundImage: AssetImage(avatarPath),
              ),
              const SizedBox(width: 6),
              Text(
                user == null ? 'Iniciar Sesión' : user.nombre,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        if (user != null && onConfirmLogout != null) ...[
          const SizedBox(width: 6),
          IconButton(
            icon: const Icon(Icons.logout, color: BakeColors.trigoDorado, size: 20),
            tooltip: 'Cerrar sesión',
            onPressed: onConfirmLogout,
          ),
        ],
        const SizedBox(width: 10),
      ],
    );
  }
}

class BakeCollapsibleSidebar extends StatelessWidget {
  final bool visible;
  final List<String> items;
  final String selectedItem;
  final ValueChanged<String> onSelect;

  const BakeCollapsibleSidebar({
    super.key,
    required this.visible,
    required this.items,
    required this.selectedItem,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Container(
      width: 220,
      color: BakeColors.barraLateral,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 14),
        itemCount: items.length,
        itemBuilder: (_, idx) {
          final label = items[idx];
          final active = selectedItem == label;
          return ListTile(
            dense: true,
            selected: active,
            selectedTileColor: BakeColors.caramelo.withValues(alpha: 0.28),
            title: Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : Colors.white70,
                fontWeight: active ? FontWeight.bold : FontWeight.w400,
                fontSize: 13,
              ),
            ),
            onTap: () => onSelect(label),
          );
        },
      ),
    );
  }
}