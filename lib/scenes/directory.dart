import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/directory.dart' as logic;
import 'package:tpexplorer/scenes/action.dart' as scenes;
import 'package:tpexplorer/scenes/navigator.dart' as scenes;
import 'package:tpexplorer/scenes/tabctrl.dart' as scenes;

class DirectoryWidget extends StatefulWidget {
	const DirectoryWidget({super.key});

	@override
	State<DirectoryWidget> createState() => DirectoryState();
}

class DirectoryState extends State<DirectoryWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.directory);
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	int current = 0;

	void selectTab(int index) {
		setState(() => current = index);
	}

	void addTab() {
		setState(() {
			final logic.Directory tab = logic.Directory('新标签');
			logic.tabs.add(tab);
			logic.current = tab;
			current = logic.tabs.length - 1;
		});
	}

	void closeTab(int index) {
		if (logic.tabs.length == 1) return;
		setState(() {
			logic.tabs.removeAt(index);
			if (current > index) {
				current -= 1;
			} else if (current >= logic.tabs.length) {
				current = logic.tabs.length - 1;
			}
		});
	}

	@override
	Widget build(BuildContext context) {
		return Column(
			children: [
				scenes.TabCtrlWidget(onAdd: addTab),
				Expanded(
					child: IndexedStack(
						index: current,
						children: [
							for (final tab in logic.tabs) DirectoryPage(key: ValueKey(tab), path: tab),
						],
					),
				),
			],
		);
	}
}

class DirectoryPage extends StatelessWidget {
	const DirectoryPage({super.key, required this.path});

	final logic.Directory path;

	@override
	Widget build(BuildContext context) {
		return Column(
			children: [
				const scenes.NavigatorWidget(),
				const scenes.ActionWidget(),
				Expanded(
					child: Row(
						children: [
							const SizedBox(width: 248, child: ColoredBox(color: Colors.white)),
							const ColoredBox(color: Color(0xFFE5E5E5), child: SizedBox(width: 1)),
							Expanded(
								child: ColoredBox(
									color: Colors.white,
									child: Align(
										alignment: Alignment.topLeft,
										child: Padding(
											padding: const EdgeInsets.all(12),
											child: Text(path.root, style: const TextStyle(fontSize: 13, color: Color(0xFF1F1F1F))),
										),
									),
								),
							),
						],
					),
				),
			],
		);
	}
}
