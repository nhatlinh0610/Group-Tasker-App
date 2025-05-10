import '/index.dart';

/// Widget hiển thị các trạng thái loading với nhiều kiểu khác nhau
class LoadingState extends StatelessWidget {
  /// Màu sắc chính của indicator
  final Color color;

  /// Thông điệp hiển thị dưới indicator
  final String? message;

  /// Kích thước của indicator
  final double size;

  /// Độ dày của đường viền indicator
  final double strokeWidth;

  /// Quyết định có hiển thị thông điệp hay không
  final bool showMessage;

  /// Kiểu của indicator (circular hoặc linear)
  final LoadingIndicatorType indicatorType;

  /// Animation của indicator
  final Curve curve;

  /// Màu nền của container chứa indicator (nếu có)
  final Color? backgroundColor;

  /// Hiệu ứng hiển thị (pulse, fade, bounce)
  final LoadingAnimationType animationType;

  /// Hiển thị dấu chấm động sau thông báo
  final bool showAnimatedDots;

  const LoadingState({
    Key? key,
    this.color = Colors.purple,
    this.message,
    this.size = 60,
    this.strokeWidth = 3,
    this.showMessage = true,
    this.indicatorType = LoadingIndicatorType.circular,
    this.curve = Curves.easeInOut,
    this.backgroundColor,
    this.animationType = LoadingAnimationType.none,
    this.showAnimatedDots = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Widget indicator = _buildIndicator();
    final Widget loadingWidget = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width:
              indicatorType == LoadingIndicatorType.circular ? size : size * 2,
          height: indicatorType == LoadingIndicatorType.circular ? size : 8,
          child: indicator,
        ),
        if (showMessage && message != null) ...[
          const SizedBox(height: 16),
          showAnimatedDots
              ? _AnimatedDotsText(
                text: message!,
                textStyle: TextStyle(
                  fontSize: 16,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              )
              : Text(
                message!,
                style: TextStyle(
                  fontSize: 16,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
        ],
      ],
    );

    return Center(
      child: _applyAnimation(
        backgroundColor != null
            ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: loadingWidget,
            )
            : loadingWidget,
      ),
    );
  }

  Widget _buildIndicator() {
    switch (indicatorType) {
      case LoadingIndicatorType.circular:
        return CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(color),
          strokeWidth: strokeWidth,
        );
      case LoadingIndicatorType.linear:
        return LinearProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(color),
          backgroundColor: color.withOpacity(0.2),
          minHeight: strokeWidth,
          borderRadius: BorderRadius.circular(strokeWidth / 2),
        );
      case LoadingIndicatorType.dots:
        return _DotsLoadingIndicator(color: color, size: size);
    }
  }

  Widget _applyAnimation(Widget child) {
    switch (animationType) {
      case LoadingAnimationType.pulse:
        return _PulseAnimation(child: child, curve: curve);
      case LoadingAnimationType.fade:
        return _FadeAnimation(child: child, curve: curve);
      case LoadingAnimationType.bounce:
        return _BounceAnimation(child: child, curve: curve);
      case LoadingAnimationType.none:
      default:
        return child;
    }
  }
}

/// Kiểu hiệu ứng loading
enum LoadingAnimationType { none, pulse, fade, bounce }

/// Kiểu indicator loading
enum LoadingIndicatorType { circular, linear, dots }

/// Animation hiệu ứng nhấp nháy
class _PulseAnimation extends StatefulWidget {
  final Widget child;
  final Curve curve;

  const _PulseAnimation({required this.child, this.curve = Curves.easeInOut});

  @override
  State<_PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<_PulseAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _animation, child: widget.child);
  }
}

/// Animation hiệu ứng mờ dần
class _FadeAnimation extends StatefulWidget {
  final Widget child;
  final Curve curve;

  const _FadeAnimation({required this.child, this.curve = Curves.easeInOut});

  @override
  State<_FadeAnimation> createState() => _FadeAnimationState();
}

class _FadeAnimationState extends State<_FadeAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0.6,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _animation, child: widget.child);
  }
}

/// Animation hiệu ứng nảy lên
class _BounceAnimation extends StatefulWidget {
  final Widget child;
  final Curve curve;

  const _BounceAnimation({required this.child, this.curve = Curves.elasticOut});

  @override
  State<_BounceAnimation> createState() => _BounceAnimationState();
}

class _BounceAnimationState extends State<_BounceAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: false);

    _animation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -15.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -15.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Custom indicator dạng chấm nhảy
class _DotsLoadingIndicator extends StatefulWidget {
  final Color color;
  final double size;

  const _DotsLoadingIndicator({required this.color, required this.size});

  @override
  State<_DotsLoadingIndicator> createState() => _DotsLoadingIndicatorState();
}

class _DotsLoadingIndicatorState extends State<_DotsLoadingIndicator>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();

    _controllers = List.generate(
      3,
      (index) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 600),
      ),
    );

    _animations =
        _controllers
            .map(
              (controller) => Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(parent: controller, curve: Curves.easeInOut),
              ),
            )
            .toList();

    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 200), () {
        if (mounted) {
          _controllers[i].repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AnimatedBuilder(
            animation: _animations[index],
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, -10 * _animations[index].value),
                child: Container(
                  width: widget.size / 6,
                  height: widget.size / 6,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Dialog hiển thị loading với nhiều tùy chọn
class LoadingDialog extends StatelessWidget {
  /// Thông điệp hiển thị trong dialog
  final String message;

  /// Màu chủ đạo của dialog
  final Color color;

  /// Kiểu indicator
  final LoadingIndicatorType indicatorType;

  /// Có thể đóng bằng cách chạm ra ngoài
  final bool barrierDismissible;

  /// Kiểu animation của dialog
  final LoadingAnimationType animationType;

  /// Hàm callback khi dialog hiển thị xong
  final VoidCallback? onShow;

  /// Hiển thị dấu chấm động
  final bool showAnimatedDots;

  const LoadingDialog({
    Key? key,
    this.message = 'Đang xử lý',
    this.color = Colors.purple,
    this.indicatorType = LoadingIndicatorType.circular,
    this.barrierDismissible = false,
    this.animationType = LoadingAnimationType.none,
    this.onShow,
    this.showAnimatedDots = true,
  }) : super(key: key);

  /// Hiển thị dialog loading với nhiều tùy chọn
  static Future<void> show(
    BuildContext context, {
    String message = 'Đang xử lý',
    Color color = Colors.purple,
    LoadingIndicatorType indicatorType = LoadingIndicatorType.circular,
    bool barrierDismissible = false,
    LoadingAnimationType animationType = LoadingAnimationType.none,
    VoidCallback? onShow,
    bool showAnimatedDots = true,
  }) {
    final dialog = showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext dialogContext) {
        return LoadingDialog(
          message: message,
          color: color,
          indicatorType: indicatorType,
          barrierDismissible: barrierDismissible,
          animationType: animationType,
          onShow: onShow,
          showAnimatedDots: showAnimatedDots,
        );
      },
    );

    return dialog;
  }

  /// Đóng dialog loading
  static void hide(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
  }

  @override
  Widget build(BuildContext context) {
    // Gọi callback onShow sau khi dialog hiển thị
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (onShow != null) {
        onShow!();
      }
    });

    return WillPopScope(
      onWillPop: () async => barrierDismissible,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: _buildDialogContent(context),
      ),
    );
  }

  Widget _buildDialogContent(BuildContext context) {
    final Widget content = Container(
      padding: const EdgeInsets.all(24),
      constraints: const BoxConstraints(maxWidth: 280),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 48, height: 48, child: _buildIndicator()),
          const SizedBox(height: 20),
          showAnimatedDots
              ? _AnimatedDotsText(
                text: message,
                textStyle: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              )
              : Text(
                message,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
                textAlign: TextAlign.center,
              ),
        ],
      ),
    );

    // Áp dụng animation nếu được yêu cầu
    switch (animationType) {
      case LoadingAnimationType.fade:
        return _FadeInDialogAnimation(child: content);
      case LoadingAnimationType.bounce:
        return _ScaleInDialogAnimation(child: content);
      case LoadingAnimationType.pulse:
        return _PulseAnimation(child: content);
      case LoadingAnimationType.none:
      default:
        return content;
    }
  }

  Widget _buildIndicator() {
    switch (indicatorType) {
      case LoadingIndicatorType.circular:
        return CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(color),
          strokeWidth: 3,
        );
      case LoadingIndicatorType.linear:
        return LinearProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(color),
          backgroundColor: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(1.5),
        );
      case LoadingIndicatorType.dots:
        return _DotsLoadingIndicator(color: color, size: 48);
    }
  }
}

/// Widget hiển thị văn bản với hiệu ứng 3 dấu chấm nhảy
class _AnimatedDotsText extends StatefulWidget {
  final String text;
  final TextStyle textStyle;
  final int numDots;
  final Duration animationDuration;

  const _AnimatedDotsText({
    required this.text,
    required this.textStyle,
    this.numDots = 3,
    this.animationDuration = const Duration(milliseconds: 300),
  });

  @override
  State<_AnimatedDotsText> createState() => _AnimatedDotsTextState();
}

class _AnimatedDotsTextState extends State<_AnimatedDotsText>
    with SingleTickerProviderStateMixin {
  late Timer _timer;
  int _currentDots = 0;

  @override
  void initState() {
    super.initState();
    // Tạo timer để cập nhật số lượng dấu chấm theo thời gian
    _timer = Timer.periodic(widget.animationDuration, (timer) {
      if (mounted) {
        setState(() {
          _currentDots = (_currentDots + 1) % (widget.numDots + 1);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: widget.text,
        style: widget.textStyle,
        children: [
          TextSpan(text: '.' * _currentDots, style: widget.textStyle),
          // Thêm khoảng trống để giữ văn bản cân đối
          TextSpan(
            text: ' ' * (widget.numDots - _currentDots),
            style: widget.textStyle.copyWith(color: Colors.transparent),
          ),
        ],
      ),
    );
  }
}

/// Animation hiệu ứng hiện dần cho dialog
class _FadeInDialogAnimation extends StatefulWidget {
  final Widget child;

  const _FadeInDialogAnimation({required this.child});

  @override
  State<_FadeInDialogAnimation> createState() => _FadeInDialogAnimationState();
}

class _FadeInDialogAnimationState extends State<_FadeInDialogAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _fadeAnimation, child: widget.child);
  }
}

/// Animation hiệu ứng phóng to cho dialog
class _ScaleInDialogAnimation extends StatefulWidget {
  final Widget child;

  const _ScaleInDialogAnimation({required this.child});

  @override
  State<_ScaleInDialogAnimation> createState() =>
      _ScaleInDialogAnimationState();
}

class _ScaleInDialogAnimationState extends State<_ScaleInDialogAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scaleAnimation, child: widget.child);
  }
}
