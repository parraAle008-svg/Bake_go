import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/bake_theme.dart';

class BlurredModalBackdrop extends StatelessWidget {
  final Widget child;
  const BlurredModalBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4.5, sigmaY: 4.5),
            child: Container(color: BakeColors.espressoOscuro.withValues(alpha: 0.48)),
          ),
        ),
        Center(child: child),
      ],
    );
  }
}

class InteractiveHoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double hoverScale;

  const InteractiveHoverCard({
    super.key,
    required this.child,
    this.onTap,
    this.hoverScale = 1.03,
  });

  @override
  State<InteractiveHoverCard> createState() => _InteractiveHoverCardState();
}

class _InteractiveHoverCardState extends State<InteractiveHoverCard> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _active = true),
      onExit: (_) => setState(() => _active = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _active = true),
        onTapUp: (_) {
          setState(() => _active = false);
          widget.onTap?.call();
        },
        onTapCancel: () => setState(() => _active = false),
        child: AnimatedScale(
          scale: _active ? widget.hoverScale : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

class TapScaleImage extends StatefulWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;

  const TapScaleImage({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.onTap,
  });

  @override
  State<TapScaleImage> createState() => _TapScaleImageState();
}

class _TapScaleImageState extends State<TapScaleImage> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _pressed = true),
      onExit: (_) => setState(() => _pressed = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap?.call();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 1.06 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: ClipRRect(
            borderRadius: widget.borderRadius,
            child: Image.asset(
              widget.assetPath,
              width: widget.width,
              height: widget.height,
              fit: widget.fit,
              errorBuilder: (_, __, ___) => Container(
                width: widget.width,
                height: widget.height ?? 140,
                color: BakeColors.arenaSuave,
                alignment: Alignment.center,
                child: const Icon(Icons.bakery_dining, color: BakeColors.caramelo, size: 34),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CarouselWithArrows extends StatefulWidget {
  final List<Widget> children;
  final double height;
  final bool autoPlay;
  final Duration autoPlayInterval;

  const CarouselWithArrows({
    super.key,
    required this.children,
    this.height = 210,
    this.autoPlay = false,
    this.autoPlayInterval = const Duration(seconds: 4),
  });

  @override
  State<CarouselWithArrows> createState() => _CarouselWithArrowsState();
}

class _CarouselWithArrowsState extends State<CarouselWithArrows> {
  final PageController _controller = PageController();
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay && widget.children.length > 1) {
      _timer = Timer.periodic(widget.autoPlayInterval, (_) {
        if (!mounted || widget.children.isEmpty) return;
        _next();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _prev() {
    if (widget.children.isEmpty) return;
    final nextIdx = (_index - 1 + widget.children.length) % widget.children.length;
    setState(() => _index = nextIdx);
    if (_controller.hasClients) {
      _controller.animateToPage(nextIdx, duration: const Duration(milliseconds: 260), curve: Curves.easeInOut);
    }
  }

  void _next() {
    if (widget.children.isEmpty) return;
    final nextIdx = (_index + 1) % widget.children.length;
    setState(() => _index = nextIdx);
    if (_controller.hasClients) {
      _controller.animateToPage(nextIdx, duration: const Duration(milliseconds: 260), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PageView(
            controller: _controller,
            onPageChanged: (i) => setState(() => _index = i),
            children: widget.children,
          ),
          if (widget.children.length > 1) ...[
            Positioned(
              left: 8,
              child: CircleAvatar(
                backgroundColor: BakeColors.espresso.withValues(alpha: 0.82),
                child: IconButton(
                  icon: const Icon(Icons.chevron_left, color: Colors.white),
                  onPressed: _prev,
                ),
              ),
            ),
            Positioned(
              right: 8,
              child: CircleAvatar(
                backgroundColor: BakeColors.espresso.withValues(alpha: 0.82),
                child: IconButton(
                  icon: const Icon(Icons.chevron_right, color: Colors.white),
                  onPressed: _next,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Future<bool> confirmLogoutDialog(BuildContext context) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => BlurredModalBackdrop(
      child: AlertDialog(
        backgroundColor: BakeColors.cremaTarjeta,
        title: const Text('Cerrar sesión'),
        content: const Text('¿Deseas cerrar tu sesión actual en BAKE GO?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: BakeColors.caramelo, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    ),
  );
  return res ?? false;
}