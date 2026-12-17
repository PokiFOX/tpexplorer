import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/task.dart' as logic;

class TaskQueueWidget extends StatefulWidget {
	const TaskQueueWidget({super.key});

	@override
	State<TaskQueueWidget> createState() => TaskQueueState();
}

class TaskQueueState extends State<TaskQueueWidget> with tapah.Callback, SingleTickerProviderStateMixin {
	late AnimationController motion;
	Timer? hideTimer;
	bool shown = false;

	@override
	void initState() {
		super.initState();
		motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
		motion.addStatusListener((AnimationStatus status) {
			if (status != AnimationStatus.dismissed || logic.taskQueue.open) return;
			if (mounted == false) return;
			setState(() {
				shown = false;
			});
		});
		initCallback(tapah.SceneID.task);
		addCallback(tapah.EventType.task, () {
			if (mounted == false) return;
			if (logic.taskQueue.tasks.isEmpty) {
				hideTimer?.cancel();
				logic.taskQueue.open = false;
				shown = false;
				setState(() {});
				return;
			}
			if (logic.taskQueue.open) {
				shown = true;
				motion.forward();
				if (logic.taskQueue.held) {
					hideTimer?.cancel();
				} else {
					arm();
				}
			} else if (shown) {
				hideTimer?.cancel();
				motion.reverse();
			}
			setState(() {});
		});
	}

	void arm() {
		hideTimer?.cancel();
		hideTimer = Timer(const Duration(seconds: 3), () {
			if (mounted == false) return;
			logic.taskQueue.open = false;
			motion.reverse();
			setState(() {});
		});
	}

	void shrink() {
		hideTimer?.cancel();
		logic.taskQueue.open = false;
		motion.reverse();
		setState(() {});
	}

	Rect? buttonRect() {
		final BuildContext? target = logic.taskButtonKey.currentContext;
		if (target == null) return null;
		final RenderObject? box = target.findRenderObject();
		if (box is! RenderBox || box.hasSize == false) return null;
		final RenderBox? stack = context.findAncestorRenderObjectOfType<RenderStack>();
		if (stack == null || stack.hasSize == false) return null;
		final Offset origin = box.localToGlobal(Offset.zero, ancestor: stack);
		return origin & box.size;
	}

	@override
	void dispose() {
		hideTimer?.cancel();
		motion.dispose();
		uninitCallback();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		if (shown == false || logic.taskQueue.tasks.isEmpty) return const SizedBox.shrink();
		return Positioned.fill(
			child: LayoutBuilder(
				builder: (BuildContext context, BoxConstraints constraints) {
					return AnimatedBuilder(
						animation: motion,
						builder: (BuildContext context, Widget? child) {
							final Rect? button = buttonRect();
							final double t = motion.value;
							const double fullWidth = 440;
							const double fullHeight = 480;
							final double buttonWidth = button?.width ?? 34;
							final double buttonHeight = button?.height ?? 34;
							final double width = buttonWidth + (fullWidth - buttonWidth) * t;
							final double height = buttonHeight + (fullHeight - buttonHeight) * t;
							final double fromX = button == null ? constraints.maxWidth - 28 : button.center.dx;
							final double fromY = button == null ? 66 : button.center.dy;
							final double x = fromX + (constraints.maxWidth / 2 - fromX) * t - width / 2;
							final double y = fromY + (constraints.maxHeight / 2 - fromY) * t - height / 2;
							return Stack(
								children: [
									Positioned(
										left: x,
										top: y,
										width: width,
										height: height,
										child: FittedBox(
											fit: BoxFit.fill,
											child: SizedBox(
												width: fullWidth,
												height: fullHeight,
												child: child!,
											),
										),
									),
								],
							);
						},
						child: taskCard(),
					);
				},
			),
		);
	}

	Widget taskCard() {
		return Material(
			elevation: 8,
			color: Colors.white,
			borderRadius: BorderRadius.circular(12),
			clipBehavior: Clip.hardEdge,
			child: Column(
				crossAxisAlignment: CrossAxisAlignment.stretch,
				children: [
					Padding(
						padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
						child: Row(
							children: [
								const Expanded(child: Text('任务', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
								IconButton(
									onPressed: shrink,
									icon: const Icon(Icons.unfold_less, size: 18),
								),
							],
						),
					),
					Expanded(
						child: ListView(
							padding: const EdgeInsets.symmetric(horizontal: 12),
							children: <Widget>[for (final logic.Task task in logic.taskQueue.tasks) task.row()],
						),
					),
					Padding(
						padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
						child: Text('${logic.taskQueue.tasks.length} 个任务', style: const TextStyle(fontSize: 12)),
					),
				],
			),
		);
	}
}
