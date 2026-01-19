import 'package:flutter/material.dart';
import 'dart:async';
import '../../../core/constants/app_constants.dart';

/// Hero Banner Widget
/// 
/// Widget hiển thị banner/slider ở đầu trang chủ với modern design.
/// Hỗ trợ:
/// - Single banner hoặc carousel với auto-play
/// - Click để navigate
/// - Responsive design
/// - Smooth animations
/// - Modern gradient backgrounds
class HeroBanner extends StatefulWidget {
  /// Danh sách banners (nếu có nhiều banner, sẽ hiển thị carousel)
  final List<BannerItem> banners;

  /// Chiều cao banner (mặc định: 350)
  final double height;

  /// Auto play carousel (mặc định: true)
  final bool autoPlay;

  /// Duration giữa các slide (mặc định: 5 giây)
  final Duration autoPlayInterval;

  const HeroBanner({
    super.key,
    required this.banners,
    this.height = 350,
    this.autoPlay = true,
    this.autoPlayInterval = const Duration(seconds: 5),
  });

  @override
  State<HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<HeroBanner> {
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    if (widget.autoPlay && widget.banners.length > 1) {
      _startAutoPlay();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _autoPlayTimer?.cancel();
    super.dispose();
  }

  /// Start auto play
  void _startAutoPlay() {
    _autoPlayTimer = Timer.periodic(widget.autoPlayInterval, (timer) {
      if (_currentPage < widget.banners.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) {
      return const SizedBox.shrink();
    }

    // Nếu chỉ có 1 banner, hiển thị đơn giản
    if (widget.banners.length == 1) {
      return _buildSingleBanner(context, widget.banners[0]);
    }

    // Nếu có nhiều banner, hiển thị carousel
    return _buildCarousel(context);
  }

  /// Build single banner
  Widget _buildSingleBanner(BuildContext context, BannerItem banner) {
    return GestureDetector(
      onTap: banner.onTap,
      child: Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          image: banner.imageUrl != null
              ? DecorationImage(
                  image: NetworkImage(banner.imageUrl!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: banner.imageUrl == null
            ? _buildPlaceholder(context, banner)
            : _buildOverlay(context, banner),
      ),
    );
  }

  /// Build carousel với PageView
  Widget _buildCarousel(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: widget.banners.length,
            itemBuilder: (context, index) {
              return _buildSingleBanner(context, widget.banners[index]);
            },
          ),
          // Page Indicators
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.banners.length, (index) {
                return Container(
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  /// Build placeholder khi không có ảnh
  Widget _buildPlaceholder(BuildContext context, BannerItem banner) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
            Theme.of(context).colorScheme.tertiary ?? Theme.of(context).colorScheme.primary,
          ],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (banner.icon != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    banner.icon,
                    size: 64,
                    color: Colors.white,
                  ),
                ),
              if (banner.title != null) ...[
                const SizedBox(height: 24),
                Text(
                  banner.title!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (banner.subtitle != null) ...[
                const SizedBox(height: 12),
                Text(
                  banner.subtitle!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 18,
                    shadows: const [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (banner.onTap != null) ...[
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: banner.onTap,
                  icon: const Icon(Icons.shopping_bag),
                  label: const Text('Mua sắm ngay'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    backgroundColor: Colors.white,
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Build overlay với text
  Widget _buildOverlay(BuildContext context, BannerItem banner) {
    if (banner.title == null && banner.subtitle == null) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.6),
          ],
        ),
      ),
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (banner.title != null)
                Text(
                  banner.title!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              if (banner.subtitle != null) ...[
                const SizedBox(height: 12),
                Text(
                  banner.subtitle!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.95),
                    fontSize: 18,
                    shadows: const [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ],
              if (banner.onTap != null) ...[
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: banner.onTap,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Khám phá ngay'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    backgroundColor: Colors.white,
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Banner Item Data Class
class BannerItem {
  /// URL ảnh banner
  final String? imageUrl;

  /// Tiêu đề banner
  final String? title;

  /// Phụ đề banner
  final String? subtitle;

  /// Icon (dùng khi không có ảnh)
  final IconData? icon;

  /// Callback khi click vào banner
  final VoidCallback? onTap;

  BannerItem({
    this.imageUrl,
    this.title,
    this.subtitle,
    this.icon,
    this.onTap,
  });
}
