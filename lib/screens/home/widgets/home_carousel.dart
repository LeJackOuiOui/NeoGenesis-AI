import 'dart:async';

import 'package:flutter/material.dart';

import '../../../config/theme/app_theme.dart';

class _Slide {
  final String title;
  final String subtitle;

  /// Imagen rasterizada de fondo (.webp, .png o .jpg).
  /// Si es null se usa el degradado de marca con el logo.
  final String? image;

  const _Slide({required this.title, required this.subtitle, this.image});
}

/// Carrusel informativo de la pantalla de inicio (visitantes sin sesión).
class HomeCarousel extends StatefulWidget {
  const HomeCarousel({super.key});

  @override
  State<HomeCarousel> createState() => _HomeCarouselState();
}

class _HomeCarouselState extends State<HomeCarousel> {
  static const _slides = [
    _Slide(
      image: 'assets/images/carousel_1.webp',
      title: 'Optimiza la Gestión Humana',
      subtitle:
          'Potencia el desarrollo de tu equipo con herramientas inteligentes.',
    ),
    _Slide(
      image: 'assets/images/carousel_2.webp',
      title: 'Selección de Talento con IA',
      subtitle: 'Compara hojas de vida con cada vacante y ahorra tiempo.',
    ),
    _Slide(
      image: 'assets/images/carousel_3.webp',
      title: 'Toma de Decisiones con IA',
      subtitle: 'Analíticas avanzadas en tiempo real para tu organización.',
    ),
  ];

  final PageController _controller = PageController();
  final ValueNotifier<int> _page = ValueNotifier<int>(0);
  Timer? _timer;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_controller.hasClients) return;
      _goTo(
        (_page.value + 1) % _slides.length,
        const Duration(milliseconds: 600),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    for (final slide in _slides) {
      final path = slide.image;
      if (path != null) {
        precacheImage(AssetImage(path), context);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _page.dispose();
    super.dispose();
  }

  void _goTo(int index, [Duration? duration]) {
    _controller.animateToPage(
      index,
      duration: duration ?? const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _next() => _goTo((_page.value + 1) % _slides.length);

  void _previous() =>
      _goTo((_page.value - 1 + _slides.length) % _slides.length);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = (constraints.maxWidth * 0.38).clamp(220.0, 360.0);

        return SizedBox(
          height: height,
          child: Stack(
            children: [
              PageView.builder(
                controller: _controller,
                onPageChanged: (index) => _page.value = index,
                itemCount: _slides.length,
                itemBuilder: (context, index) =>
                    RepaintBoundary(child: _SlideCard(_slides[index])),
              ),
              Positioned(
                left: 16,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _NavButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Anterior',
                    onPressed: _previous,
                  ),
                ),
              ),
              Positioned(
                right: 16,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _NavButton(
                    icon: Icons.arrow_forward_ios_rounded,
                    tooltip: 'Siguiente',
                    onPressed: _next,
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: ValueListenableBuilder<int>(
                  valueListenable: _page,
                  builder: (context, currentPage, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _slides.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == currentPage ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(
                                alpha: i == currentPage ? 0.95 : 0.5,
                              ),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _NavButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.4),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: Colors.white, size: 20),
        onPressed: onPressed,
        splashColor: Colors.white.withValues(alpha: 0.2),
        highlightColor: Colors.transparent,
      ),
    );
  }
}

class _SlideCard extends StatelessWidget {
  final _Slide slide;

  const _SlideCard(this.slide);

  Widget _background() {
    final image = slide.image;
    if (image != null) {
      return Image.asset(
        image,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey[300],
          child: const Center(
            child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryGreen, Color(0xFF008F3D)],
        ),
      ),
      child: Align(
        alignment: const Alignment(0.7, -0.3),
        child: Image.asset(
          'assets/images/logo_Neogenesis.png',
          height: 120,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.auto_awesome, size: 96, color: Colors.white54),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _background(),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.75),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 28,
              left: 56,
              right: 56,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    slide.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    slide.subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
