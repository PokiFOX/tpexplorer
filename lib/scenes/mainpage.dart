import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/logic/entity.dart' as logic;
import 'package:tpexplorer/scenes/detail.dart' as scenes;
import 'package:tpexplorer/scenes/status.dart' as scenes;
import 'package:tpexplorer/scenes/tabctrl.dart' as scenes;
import 'package:tpexplorer/scenes/task.dart' as scenes;

class MainPageWidget extends StatefulWidget {
	const MainPageWidget({super.key});

	@override
	State<MainPageWidget> createState() => MainPageState();
}

class MainPageState extends State<MainPageWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.mainpage);
		addCallback(tapah.EventType.selectfolder, () {
			if (mounted == false) return;
			setState(() {});
		});
		addCallback(tapah.EventType.view, () {
			if (mounted == false) return;
			setState(() {});
		});
		addCallback(tapah.EventType.clip, () {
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
		final logic.Entity shown = logic.current ?? logic.tabs.first;
		final int index = logic.tabs.indexOf(shown);
		return Scaffold(
			backgroundColor: Colors.grey[200],
			body: Padding(
				padding: const EdgeInsets.only(top: 8),
				child: Stack(
					children: [
						Column(
							children: [
								scenes.TabCtrlWidget(),
								Expanded(
									child: IndexedStack(
										index: index < 0 ? 0 : index,
										children: [
											for (final tab in logic.tabs) scenes.DetailPage(key: ValueKey(tab)),
										],
									),
								),
								scenes.StatusWidget(),
							],
						),
						scenes.TaskQueueWidget(),
					],
				),
			),
		);
	}
}
