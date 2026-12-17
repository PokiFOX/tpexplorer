import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/task.dart' as logic;

class TaskQueueWidget extends StatefulWidget {
	const TaskQueueWidget({super.key});

	@override
	State<TaskQueueWidget> createState() => TaskQueueState();
}

class TaskQueueState extends State<TaskQueueWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.task);
		addCallback(tapah.EventType.task, () {
			if (mounted == false) return;
			setState(() {});
		});
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		if (logic.taskQueue.tasks.isEmpty) return const SizedBox.shrink();
		return Positioned(
			top: 16,
			right: 16,
			child: Material(
				elevation: 8,
				color: Colors.white,
				borderRadius: BorderRadius.circular(12),
				child: SizedBox(
					width: 440,
					height: 480,
					child: Column(
						crossAxisAlignment: CrossAxisAlignment.stretch,
						children: [
							const Padding(
								padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
								child: Text('任务', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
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
				),
			),
		);
	}
}
