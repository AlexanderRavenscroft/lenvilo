import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:gap/gap.dart';
import 'package:lottie/lottie.dart';
import 'package:storefront/shared/widgets/curved_background.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class SlideshowLottieSlide {
  final String title;
  final String description;
  final LottieProvider animation;

  const SlideshowLottieSlide({
    required this.animation,
    required this.title,
    required this.description,
  });
}

class Slideshow<T> extends StatefulWidget {
  final List<T> slides;
  final String Function(T) titleBuilder;
  final String Function(T) descriptionBuilder;
  final ImageProvider<Object> Function(T)? imageBuilder;
  final LottieProvider Function(T)? animationBuilder;
  final Duration slideDuration;
  final bool autoPlay;
  final bool loop;
  final double height;

  const Slideshow({
    super.key,
    required this.slides,
    required this.titleBuilder,
    required this.descriptionBuilder,
    required ImageProvider<Object> Function(T) this.imageBuilder,
    this.slideDuration = const Duration(seconds: 5),
    this.autoPlay = true,
    this.loop = true,
    this.height = 160,
  }) : animationBuilder = null;

  const Slideshow.lottie({
    super.key,
    required this.slides,
    required this.titleBuilder,
    required this.descriptionBuilder,
    required LottieProvider Function(T) this.animationBuilder,
    this.slideDuration = const Duration(seconds: 5),
    this.autoPlay = true,
    this.loop = true,
    this.height = 440,
  }) : imageBuilder = null;

  @override
  State<Slideshow<T>> createState() => _SlideshowState<T>();
}

class _SlideshowState<T> extends State<Slideshow<T>>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const double _indicatorWidth = 128;

  final Set<int> _activePointers = {};
  final Set<int> _readySlides = {};
  late final PageController _pageController;
  late final AnimationController _progressController;
  int _currentIndex = 0;
  int _currentPage = 0;
  int _slidesRevision = 0;
  bool _isAppActive = true;
  bool _isVisible = true;
  bool _isScrolling = false;
  bool _isResetting = false;

  @override
  void initState() {
    super.initState();
    _currentPage = _pageForSlide(_currentIndex);
    _pageController = PageController(
      initialPage: _currentPage,
      keepPage: false,
    );
    _progressController = AnimationController(
      vsync: this,
      duration: widget.slideDuration,
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener(_onProgressStatusChanged);
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    _isAppActive =
        lifecycleState == null || lifecycleState == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isVisible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    _syncProgress();
  }

  @override
  void didUpdateWidget(covariant Slideshow<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final slidesChanged =
        !listEquals(oldWidget.slides, widget.slides) ||
        (oldWidget.imageBuilder == null) != (widget.imageBuilder == null);
    final loopChanged = oldWidget.loop != widget.loop;
    if (slidesChanged || loopChanged) {
      final revision = ++_slidesRevision;
      _readySlides.clear();
      _currentIndex = widget.slides.isEmpty
          ? 0
          : _currentIndex.clamp(0, widget.slides.length - 1).toInt();
      _currentPage = _pageForSlide(_currentIndex);
      _isResetting = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || revision != _slidesRevision) return;
        if (_pageController.hasClients) {
          _pageController.jumpToPage(_currentPage);
        }
        _isScrolling = false;
        _isResetting = false;
        _syncProgress();
      });
    }
    if (slidesChanged ||
        loopChanged ||
        oldWidget.slideDuration != widget.slideDuration) {
      _progressController.duration = widget.slideDuration;
      _progressController.reset();
    }
    _syncProgress();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppActive = state == AppLifecycleState.resumed;
    if (!_isAppActive) _activePointers.clear();
    _syncProgress();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _progressController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return const SizedBox.shrink();

    final viewport = NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.slides.length + (widget.loop ? 2 : 0),
        onPageChanged: _onPageChanged,
        itemBuilder: (context, page) {
          final index = _slideForPage(page);
          final slide = widget.slides[index];
          return _SlideshowPage(
            key: ValueKey((_slidesRevision, page)),
            title: widget.titleBuilder(slide),
            description: widget.descriptionBuilder(slide),
            image: widget.imageBuilder?.call(slide),
            animation: widget.animationBuilder?.call(slide),
            mediaHeight: widget.height,
            indicators: SizedBox(
              width: _indicatorWidth,
              child: _buildIndicators(context),
            ),
            onMediaReady: () {
              if (_readySlides.add(index)) _syncProgress();
            },
          );
        },
      ),
    );
    return Listener(
      onPointerDown: (event) {
        _activePointers.add(event.pointer);
        _syncProgress();
      },
      onPointerUp: _onPointerReleased,
      onPointerCancel: _onPointerReleased,
      child: Stack(
        children: [
          Visibility(
            visible: false,
            maintainSize: true,
            maintainState: true,
            maintainAnimation: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Gap(widget.height),
                if (widget.animationBuilder != null) const Gap(AppSpacing.xxl),
                Stack(
                  children: [
                    for (final slide in widget.slides)
                      _SlideshowCaption(
                        title: widget.titleBuilder(slide),
                        description: widget.descriptionBuilder(slide),
                        isImage: widget.imageBuilder != null,
                        indicators: const Gap(AppSpacing.xs),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: widget.imageBuilder != null
                ? ClipPath(
                    clipper: const CurvedBackgroundClipper(),
                    child: viewport,
                  )
                : viewport,
          ),
        ],
      ),
    );
  }

  void _syncProgress() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncProgress();
      });
      return;
    }
    final canAdvance =
        _isAppActive &&
        _isVisible &&
        !_isScrolling &&
        !_isResetting &&
        _activePointers.isEmpty &&
        _readySlides.contains(_currentIndex);
    if (!widget.autoPlay || !canAdvance) {
      _progressController.stop();
    } else if (!_progressController.isAnimating &&
        _progressController.value < 1) {
      _progressController.forward();
    }
  }

  void _onProgressStatusChanged(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (widget.loop || _currentIndex < widget.slides.length - 1) {
      _goToPage(_currentPage + 1);
    }
  }

  void _onPageChanged(int page) {
    if (_isResetting) return;
    _currentPage = page;
    final index = _slideForPage(page);
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
      _progressController.reset();
    });
  }

  void _goToPage(int page) {
    if (_isResetting || !_pageController.hasClients) return;
    _progressController.stop();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(page);
    } else {
      _pageController.animateToPage(
        page,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.horizontal) {
      return false;
    }
    if (notification is ScrollStartNotification) {
      _isScrolling = true;
      _syncProgress();
    } else if (notification is ScrollEndNotification) {
      _isScrolling = false;
      if (!_isResetting) {
        _recenterLoop();
      }
      _syncProgress();
    }
    return false;
  }

  void _recenterLoop() {
    if (!widget.loop) return;
    final int targetPage;
    if (_currentPage == 0) {
      targetPage = widget.slides.length;
    } else if (_currentPage == widget.slides.length + 1) {
      targetPage = 1;
    } else {
      return;
    }
    final revision = _slidesRevision;
    _isResetting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || revision != _slidesRevision) return;
      _currentPage = targetPage;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(targetPage);
      }
      _isResetting = false;
      _syncProgress();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  int _pageForSlide(int index) => index + (widget.loop ? 1 : 0);

  int _slideForPage(int page) =>
      widget.loop ? (page - 1) % widget.slides.length : page;

  void _onPointerReleased(PointerEvent event) {
    _activePointers.remove(event.pointer);
    _syncProgress();
  }

  Widget _buildIndicators(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _progressController,
      builder: (context, child) => Row(
        children: [
          for (var index = 0; index < widget.slides.length; index++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs / 2,
                ),
                child: LinearProgressIndicator(
                  value: _progressForSlide(index),
                  minHeight: AppSpacing.xs,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  backgroundColor: colors.outlineVariant,
                  color: colors.onSurface,
                  stopIndicatorRadius: 0,
                  trackGap: 0,
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _progressForSlide(int index) {
    if (index < _currentIndex) return 1;
    if (index > _currentIndex) return 0;
    return _progressController.value;
  }
}

class _SlideshowPage extends StatelessWidget {
  final String title;
  final String description;
  final ImageProvider<Object>? image;
  final LottieProvider? animation;
  final double mediaHeight;
  final Widget indicators;
  final VoidCallback onMediaReady;

  const _SlideshowPage({
    super.key,
    required this.title,
    required this.description,
    required this.image,
    required this.animation,
    required this.mediaHeight,
    required this.indicators,
    required this.onMediaReady,
  });

  @override
  Widget build(BuildContext context) {
    final isImage = image != null;
    final caption = _SlideshowCaption(
      title: title,
      description: description,
      isImage: isImage,
      indicators: indicators,
    );
    return Column(
      crossAxisAlignment: isImage
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        SizedBox(height: mediaHeight, child: _buildMedia()),
        if (isImage)
          Expanded(
            child: ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainer,
              child: caption,
            ),
          )
        else ...[
          const Gap(AppSpacing.xxl),
          caption,
        ],
      ],
    );
  }

  Widget _buildMedia() {
    final image = this.image;
    if (image != null) {
      return Image(
        image: image,
        width: double.infinity,
        fit: BoxFit.cover,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) {
            onMediaReady();
            return child;
          }
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: _buildMediaError,
      );
    }
    return LottieBuilder(
      lottie: animation!,
      fit: BoxFit.contain,
      repeat: true,
      frameBuilder: (context, child, composition) {
        if (composition != null) {
          onMediaReady();
          return child;
        }
        return const Center(child: CircularProgressIndicator());
      },
      errorBuilder: _buildMediaError,
    );
  }

  Widget _buildMediaError(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    onMediaReady();
    return Center(
      child: Icon(
        AppIcons.imageUnavailable,
        size: AppIconSizes.hero,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _SlideshowCaption extends StatelessWidget {
  final String title;
  final String description;
  final bool isImage;
  final Widget indicators;

  const _SlideshowCaption({
    required this.title,
    required this.description,
    required this.isImage,
    required this.indicators,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium;
    final descriptionStyle = theme.textTheme.bodyMedium;
    final descriptionMetrics = TextPainter(
      text: TextSpan(
        text: 'Ag\nAg',
        style: DefaultTextStyle.of(context).style.merge(descriptionStyle),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final descriptionHeight = descriptionMetrics.height;
    descriptionMetrics.dispose();

    return Padding(
      padding: EdgeInsets.only(
        left: isImage ? AppSpacing.lg : AppSpacing.xxl,
        right: isImage ? AppSpacing.lg : AppSpacing.xxl,
        top: isImage ? AppSpacing.lg : 0,
        bottom: isImage ? AppSpacing.xl : 0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: isImage
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.center,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: isImage ? TextAlign.start : TextAlign.center,
            style: titleStyle?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const Gap(AppSpacing.sm),
          SizedBox(
            height: descriptionHeight,
            child: Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: isImage ? TextAlign.start : TextAlign.center,
              style: descriptionStyle?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Gap(AppSpacing.lg),
          Center(child: indicators),
        ],
      ),
    );
  }
}
