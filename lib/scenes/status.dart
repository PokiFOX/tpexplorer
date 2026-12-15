import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/entity.dart' as logic;
import 'package:tpexplorer/logic/logic.dart' as logic;

class StatusWidget extends StatefulWidget {
	const StatusWidget({super.key});

	@override
	State<StatusWidget> createState() => StatusState();
}

class StatusState extends State<StatusWidget> with tapah.Callback {
	int count = 0;

	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.status);
		showCount();
	}

	@override
	void didUpdateWidget(StatusWidget oldWidget) {
		super.didUpdateWidget(oldWidget);
		showCount();
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	Future<void> showCount() async {
		final logic.Entity directory = logic.current ?? logic.tabs.first;
		final String root = directory.root;
		if (directory.read == false) await directory.load();
		final logic.Entity shown = logic.current ?? logic.tabs.first;
		if (!mounted || shown != directory || directory.root != root) return;
		final bool hidden = logic.viewShow[logic.ViewShow.hidden.index];
		final String query = directory.search.toLowerCase();
		int total = 0;
		for (final logic.Entity entity in directory.entities) {
			if (hidden == false && entity.title.startsWith('.')) continue;
			if (query.isNotEmpty && entity.title.toLowerCase().contains(query) == false) continue;
			total += 1;
		}
		setState(() {
			count = total;
		});
	}

	@override
	Widget build(BuildContext context) {
		return Container(
			height: 28,
			padding: const EdgeInsets.symmetric(horizontal: 12),
			decoration: BoxDecoration(
				color: Colors.grey[100],
				border: Border(top: BorderSide(color: Colors.grey[300]!)),
			),
			alignment: Alignment.centerLeft,
			child: Text('$count 个项目', style: const TextStyle(fontSize: 12, color: Colors.black)),
		);
	}
}
