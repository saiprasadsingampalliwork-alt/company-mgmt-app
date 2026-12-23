import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'connects_icons.dart';

/// An app icon. Mapped glyphs play their UseAnimations Lottie motion.
///
/// A tap on the icon, or on the compact control that owns it, plays the motion
/// at the file's own timing. [active] holds a toggle icon in its on state until
/// the related action finishes.
class ConnectsIcon extends StatefulWidget {
  const ConnectsIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.active,
  });

  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  /// When set, the icon stays in the played state until this becomes false.
  final bool? active;

  @override
  State<ConnectsIcon> createState() => _ConnectsIconState();
}

class _ConnectsIconState extends State<ConnectsIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  var _loaded = false;
  var _listening = false;
  var _playToken = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    _listening = true;
  }

  @override
  void didUpdateWidget(ConnectsIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) _syncActive();
  }

  @override
  void dispose() {
    if (_listening) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
      _listening = false;
    }
    _controller.dispose();
    super.dispose();
  }

  bool get _testing =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  Duration get _timing =>
      _controller.duration ?? const Duration(milliseconds: 900);

  void _onPointer(PointerEvent event) {
    if (event is! PointerDownEvent || widget.active != null) return;
    if (!_ownsPointer(event.position)) return;
    _play();
  }

  bool _ownsPointer(Offset global) {
    final self = context.findRenderObject();
    if (self is RenderBox && self.hasSize) {
      final rect = self.localToGlobal(Offset.zero) & self.size;
      if (rect.inflate(10).contains(global)) return true;
    }
    final owner = _tapOwner();
    if (owner == null) return false;
    final box = owner.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    if (!rect.contains(global)) return false;
    final widget = owner.widget;
    final field = widget is TextField || widget is TextFormField;
    return field || box.size.height <= 96 || box.size.width <= 128;
  }

  Element? _tapOwner() {
    Element? found;
    context.visitAncestorElements((element) {
      if (_isTapTarget(element.widget)) {
        found = element;
        return false;
      }
      return true;
    });
    return found;
  }

  bool _isTapTarget(Widget widget) {
    return widget is IconButton ||
        widget is ButtonStyleButton ||
        widget is InkWell ||
        widget is InkResponse ||
        widget is ListTile ||
        widget is TextField ||
        widget is TextFormField ||
        widget is FloatingActionButton ||
        widget is PopupMenuButton ||
        widget is Chip ||
        widget is RawChip ||
        widget is Tab ||
        (widget is GestureDetector &&
            (widget.onTap != null || widget.onTapDown != null));
  }

  Future<void> _syncActive() async {
    final active = widget.active;
    if (active == null || !_loaded) return;
    final token = ++_playToken;
    if (_testing || MediaQuery.disableAnimationsOf(context)) {
      _controller.value = active ? 1 : 0;
      return;
    }
    if (active) {
      await _controller.animateTo(1, duration: _timing, curve: Curves.linear);
    } else {
      await _controller.animateBack(0, duration: _timing, curve: Curves.linear);
    }
    if (!mounted || token != _playToken) return;
  }

  Future<void> _play() async {
    if (!_loaded || widget.active != null) return;
    if (_testing || MediaQuery.disableAnimationsOf(context)) return;
    final token = ++_playToken;
    await _controller.animateTo(1, duration: _timing, curve: Curves.linear);
    if (!mounted || token != _playToken || widget.active != null) return;
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted || token != _playToken || widget.active != null) return;
    await _controller.animateBack(0, duration: _timing, curve: Curves.linear);
  }

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final requested = widget.size ?? theme.size ?? 24;
    final size = requested * 1.5;
    final color = widget.color ?? theme.color ?? Colors.black;
    final asset = connectsLottieAsset(widget.icon);
    final fallback = Icon(
      widget.icon,
      size: size,
      color: color,
      semanticLabel: widget.semanticLabel,
    );
    if (asset == null) return fallback;

    return Semantics(
      label: widget.semanticLabel,
      child: SizedBox(
        width: size,
        height: size,
        child: ColorFiltered(
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          child: Lottie.asset(
            asset,
            controller: _controller,
            width: size,
            height: size,
            fit: BoxFit.contain,
            frameRate: FrameRate.max,
            animate: false,
            repeat: false,
            onLoaded: (composition) {
              _controller.duration = composition.duration;
              _loaded = true;
              if (widget.active != null) {
                _controller.value = widget.active! ? 1 : 0;
                if (!_testing) _syncActive();
              }
            },
            errorBuilder: (context, error, stack) => fallback,
          ),
        ),
      ),
    );
  }
}
