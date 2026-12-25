import 'dart:async';

import 'package:dekap/core/providers/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ClockBuilder extends ConsumerStatefulWidget {
  const ClockBuilder(
      {super.key,
      this.interval = const Duration(seconds: 30),
      required this.builder});

  final Duration interval;
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  ConsumerState<ClockBuilder> createState() => _ClockBuilderState();
}

class _ClockBuilderState extends ConsumerState<ClockBuilder> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(ClockBuilder old) {
    super.didUpdateWidget(old);
    if (old.interval != widget.interval) _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.interval, (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, ref.watch(clockProvider)());
}
