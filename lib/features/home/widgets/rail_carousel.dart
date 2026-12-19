import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../products/models/product.dart';
import '../../products/screens/product_detail_screen.dart';
import '../../products/widgets/product_card.dart';

/// Rail with hanging products — center large & clear, sides faded.
/// Inspired by the reference videos, original implementation.
class RailCarousel extends StatefulWidget {
  final List<Product> products;
  const RailCarousel({super.key, required this.products});

  @override
  State<RailCarousel> createState() => _RailCarouselState();
}

class _RailCarouselState extends State<RailCarousel> {
  late final PageController _controller;
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.62);
    _controller.addListener(() {
      setState(() => _page = _controller.page ?? 0);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) return const SizedBox.shrink();
    final current = widget.products[_page.round().clamp(0, widget.products.length - 1)];
    return Column(
      children: [
        SizedBox(
          height: 380,
          child: Stack(
            children: [
              // the rail line
              Positioned(
                top: 26, left: 12, right: 12,
                child: Container(height: 2, color: AppColors.muted.withValues(alpha: .6)),
              ),
              PageView.builder(
                controller: _controller,
                itemCount: widget.products.length,
                itemBuilder: (context, i) {
                  final p = widget.products[i];
                  final dist = (_page - i).abs().clamp(0.0, 1.0);
                  final scale = 1 - dist * 0.22;
                  return Opacity(
                    opacity: 1 - dist * 0.45,
                    child: Transform.scale(
                      scale: scale,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(productId: p.id)),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.circle, size: 8, color: AppColors.muted),
                            Container(width: 2, height: 14, color: AppColors.muted),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: ProductImage(url: p.images.first),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Transform.rotate(
                              angle: -0.06,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFE3C2),
                                  border: Border.all(color: const Color(0xFFD8C690)),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(rs(p.effectivePrice),
                                    style: const TextStyle(fontSize: 12, color: AppColors.ink)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(current.name, style: serif(28), textAlign: TextAlign.center),
        Text(rs(current.effectivePrice),
            style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 6),
        Text(
          '${_page.round() + 1} / ${widget.products.length}',
          style: const TextStyle(color: AppColors.muted, letterSpacing: 3, fontSize: 12),
        ),
      ],
    );
  }
}

/// Scrolling offer strip (marquee) like the reference website.
class MarqueeStrip extends StatefulWidget {
  final String text;
  const MarqueeStrip({super.key, required this.text});
  @override
  State<MarqueeStrip> createState() => _MarqueeStripState();
}

class _MarqueeStripState extends State<MarqueeStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 18))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repeated = widget.text * 3;
    return Container(
      height: 34,
      decoration: const BoxDecoration(color: AppColors.maroon),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Transform.translate(
          offset: Offset(-_c.value * 600, 0),
          child: OverflowBox(
            maxWidth: double.infinity,
            alignment: Alignment.centerLeft,
            child: Text(
              repeated,
              maxLines: 1,
              style: const TextStyle(
                color: AppColors.gold, fontSize: 12, letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
