import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_becho_customer/controllers/dashboard%20controller/customer_dashboard_controller.dart';
import 'package:smart_becho_customer/core/theme/app_styles.dart';

class MarqueeText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Duration duration;
  final Axis direction;

  const MarqueeText({
    Key? key,
    required this.text,
    required this.style,
    this.duration = const Duration(seconds: 10),
    this.direction = Axis.horizontal,
  }) : super(key: key);

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 1.0, // Start from right side (outside view)
      end: -1.0,  // End at left side (outside view)
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    ));

    // Start the animation and repeat forever
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ClipRect(
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Transform.translate(
                offset: widget.direction == Axis.horizontal
                    ? Offset(_animation.value * constraints.maxWidth, 0.0)
                    : Offset(0.0, _animation.value * constraints.maxHeight),
                child: Container(
                  alignment: widget.direction == Axis.horizontal
                      ? Alignment.centerLeft
                      : Alignment.topCenter,
                  child: Text(
                    widget.text,
                    style: widget.style,
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// Alternative with better control and gap between repetitions
class ContinuousMarquee extends StatefulWidget {
  final String text;
  final TextStyle style;
  final double speed; // pixels per second
  final double gap; // gap between text repetitions

  const ContinuousMarquee({
    Key? key,
    required this.text,
    required this.style,
    this.speed = 50.0,
    this.gap = 50.0,
  }) : super(key: key);

  @override
  State<ContinuousMarquee> createState() => _ContinuousMarqueeState();
}

class _ContinuousMarqueeState extends State<ContinuousMarquee>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1), // Will be recalculated
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    ));
  }

  void _startAnimation(double containerWidth, double textWidth) {
    final totalDistance = containerWidth + textWidth + widget.gap;
    final duration = Duration(
      milliseconds: (totalDistance * 1000 / widget.speed).round(),
    );
    
    _controller.duration = duration;
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final containerWidth = constraints.maxWidth;
        
        return ClipRect(
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return CustomPaint(
                size: Size(containerWidth, constraints.maxHeight),
                painter: MarqueePainter(
                  text: widget.text,
                  textStyle: widget.style,
                  progress: _animation.value,
                  containerWidth: containerWidth,
                  gap: widget.gap,
                  onTextMeasured: (textWidth) {
                    if (!_controller.isAnimating) {
                      _startAnimation(containerWidth, textWidth);
                    }
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class MarqueePainter extends CustomPainter {
  final String text;
  final TextStyle textStyle;
  final double progress;
  final double containerWidth;
  final double gap;
  final Function(double) onTextMeasured;

  MarqueePainter({
    required this.text,
    required this.textStyle,
    required this.progress,
    required this.containerWidth,
    required this.gap,
    required this.onTextMeasured,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final textWidth = textPainter.size.width;
    onTextMeasured(textWidth);

    final totalDistance = containerWidth + textWidth + gap;
    final currentPosition = containerWidth - (progress * totalDistance);

    // Draw the main text
    textPainter.paint(
      canvas,
      Offset(currentPosition, (size.height - textPainter.size.height) / 2),
    );

    // Draw the repeated text for seamless loop
    final nextPosition = currentPosition + textWidth + gap;
    if (nextPosition < containerWidth) {
      textPainter.paint(
        canvas,
        Offset(nextPosition, (size.height - textPainter.size.height) / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Simple version - easiest to use
class SimpleMarquee extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const SimpleMarquee({
    Key? key,
    required this.child,
    this.duration = const Duration(seconds: 5),
  }) : super(key: key);

  @override
  State<SimpleMarquee> createState() => _SimpleMarqueeState();
}

class _SimpleMarqueeState extends State<SimpleMarquee>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: const Offset(-1.0, 0.0),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));
    
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SlideTransition(
        position: _animation,
        child: widget.child,
      ),
    );
  }
}