import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:gap/gap.dart';
import 'package:lottie/lottie.dart';
import 'package:storefront/shared/widgets/curved_background.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

@immutable
sealed class SlideshowItem {
  final String title;
  final String description;

  const SlideshowItem({required this.title, required this.description});
}

class SlideshowSlide extends SlideshowItem {
  final ImageProvider<Object> image;

  const SlideshowSlide({
    required this.image,
    required super.title,
    required super.description,
  });
}

class SlideshowLottieSlide extends SlideshowItem {
  final LottieProvider animation;

  const SlideshowLottieSlide({
    required this.animation,
    required super.title,
    required super.description,
  });
}

class Slideshow extends StatefulWidget {
  final List<SlideshowItem> slides;
  final Duration slideDuration;
  final bool autoPlay;
  final bool loop;
  final double height;

  const Slideshow({
    super.key,
    required List<SlideshowSlide> this.slides,
    this.slideDuration = const Duration(seconds: 5),
    this.autoPlay = true,
    this.loop = true,
    this.height = 200,
  });

  const Slideshow.lottie({
    super.key,
    required List<SlideshowLottieSlide> this.slides,
    this.slideDuration = const Duration(seconds: 5),
    this.autoPlay = true,
    this.loop = true,
    this.height = 440,
  });

  @override
  State<Slideshow> createState() => _SlideshowState();
}

class _SlideshowState extends State<Slideshow>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final Set<int> _activePointers = {};
  final Set<int> _readySlides = {};
  final ValueNotifier<bool> _mediaPlayback = ValueNotifier(false);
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
    _syncPlayback();
  }

  @override
  void didUpdateWidget(covariant Slideshow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final slidesChanged = !listEquals(oldWidget.slides, widget.slides);
    final loopChanged = oldWidget.loop != widget.loop;
    if (slidesChanged || loopChanged) {
      _slidesRevision++;
      _readySlides.clear();
      _currentIndex = _currentIndex.clamp(0, widget.slides.length - 1).toInt();
      _currentPage = _pageForSlide(_currentIndex);
      _isResetting = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_pageController.hasClients) {
          _pageController.jumpToPage(_currentPage);
        }
        _isScrolling = false;
        _isResetting = false;
        _syncPlayback();
      });
    }
    if (slidesChanged ||
        loopChanged ||
        oldWidget.slideDuration != widget.slideDuration) {
      _progressController.duration = widget.slideDuration;
      _progressController.reset();
    }
    _syncPlayback();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppActive = state == AppLifecycleState.resumed;
    if (!_isAppActive) _activePointers.clear();
    _syncPlayback();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _progressController.dispose();
    _pageController.dispose();
    _mediaPlayback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewport = NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.slides.length + (widget.loop ? 2 : 0),
        onPageChanged: _onPageChanged,
        itemBuilder: (context, page) {
          final index = _slideForPage(page);
          return _SlideshowPage(
            key: ValueKey((_slidesRevision, page)),
            slide: widget.slides[index],
            mediaHeight: widget.height,
            isActive: index == _currentIndex,
            mediaPlayback: _mediaPlayback,
            indicators: SizedBox(
              width: AppSpacing.xxxl * 2,
              child: _buildIndicators(context),
            ),
            onMediaReady: () {
              _readySlides.add(index);
              _syncPlayback();
            },
          );
        },
      ),
    );
    return Listener(
      onPointerDown: (event) {
        _activePointers.add(event.pointer);
        _syncPlayback();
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
                if (widget.slides.first is SlideshowLottieSlide)
                  const Gap(AppSpacing.xxl),
                Stack(
                  children: [
                    for (final slide in widget.slides)
                      _SlideshowCaption(
                        slide: slide,
                        indicators: const Gap(AppSpacing.xs),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: widget.slides.first is SlideshowSlide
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

  void _syncPlayback() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncPlayback();
      });
      return;
    }
    final canPlayMedia =
        _isAppActive &&
        _isVisible &&
        !_isScrolling &&
        !_isResetting &&
        _activePointers.isEmpty &&
        _readySlides.contains(_currentIndex);
    _mediaPlayback.value = canPlayMedia;
    if (!widget.autoPlay || !canPlayMedia) {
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
      _syncPlayback();
    } else if (notification is ScrollEndNotification) {
      _isScrolling = false;
      if (!_isResetting) {
        _recenterLoop();
      }
      _syncPlayback();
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
      _syncPlayback();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  int _pageForSlide(int index) => index + (widget.loop ? 1 : 0);

  int _slideForPage(int page) =>
      widget.loop ? (page - 1) % widget.slides.length : page;

  void _onPointerReleased(PointerEvent event) {
    _activePointers.remove(event.pointer);
    _syncPlayback();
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

class _SlideshowPage extends StatefulWidget {
  final SlideshowItem slide;
  final double mediaHeight;
  final Widget indicators;
  final bool isActive;
  final ValueListenable<bool> mediaPlayback;
  final VoidCallback onMediaReady;

  const _SlideshowPage({
    super.key,
    required this.slide,
    required this.mediaHeight,
    required this.indicators,
    required this.isActive,
    required this.mediaPlayback,
    required this.onMediaReady,
  });

  @override
  State<_SlideshowPage> createState() => _SlideshowPageState();
}

class _SlideshowPageState extends State<_SlideshowPage> {
  bool _mediaReadyReported = false;

  @override
  Widget build(BuildContext context) {
    final media = _buildMedia(context);
    return switch (widget.slide) {
      SlideshowSlide slide => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: widget.mediaHeight, child: media),
          Expanded(
            child: ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainer,
              child: _SlideshowCaption(
                slide: slide,
                indicators: widget.indicators,
              ),
            ),
          ),
        ],
      ),
      SlideshowLottieSlide slide => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: widget.mediaHeight, child: media),
          const Gap(AppSpacing.xxl),
          _SlideshowCaption(slide: slide, indicators: widget.indicators),
        ],
      ),
    };
  }

  Widget _buildMedia(BuildContext context) {
    switch (widget.slide) {
      case SlideshowSlide(:final image):
        return Image(
          image: image,
          width: double.infinity,
          fit: BoxFit.fill,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded || frame != null) {
              _reportMediaReady();
              return child;
            }
            return const Center(child: CircularProgressIndicator());
          },
          errorBuilder: _buildMediaError,
        );
      case SlideshowLottieSlide(:final animation):
        return ValueListenableBuilder<bool>(
          valueListenable: widget.mediaPlayback,
          builder: (context, isPlaying, child) => LottieBuilder(
            lottie: animation,
            fit: BoxFit.contain,
            repeat: true,
            frameBuilder: (context, child, composition) {
              if (composition != null) {
                _reportMediaReady();
                return child;
              }
              return const Center(child: CircularProgressIndicator());
            },
            errorBuilder: _buildMediaError,
          ),
        );
    }
  }

  Widget _buildMediaError(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    _reportMediaReady();
    return Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        size: AppSpacing.xxxl,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }

  void _reportMediaReady() {
    if (_mediaReadyReported) return;
    _mediaReadyReported = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onMediaReady();
    });
  }
}

class _SlideshowCaption extends StatelessWidget {
  final SlideshowItem slide;
  final Widget indicators;

  const _SlideshowCaption({required this.slide, required this.indicators});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isImage = slide is SlideshowSlide;
    final titleStyle = theme.textTheme.titleLarge;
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
            slide.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: isImage ? TextAlign.left : TextAlign.center,
            style: titleStyle?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          Gap(AppSpacing.sm),
          SizedBox(
            height: descriptionHeight,
            child: Text(
              slide.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: isImage ? TextAlign.left : TextAlign.center,
              style: descriptionStyle?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Gap(AppSpacing.xxl),
          Center(child: indicators),
        ],
      ),
    );
  }
}
