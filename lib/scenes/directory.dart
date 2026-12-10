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

	@override
	Widget build(BuildContext context) {
		return Column(
			children: [
				const scenes.TabCtrlWidget(),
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
				Divider(height: 1, color: Colors.grey[400]!,),
				const scenes.ActionWidget(),
				Divider(height: 1, color: Colors.grey[400]!,),
				Expanded(
					child: Row(
						children: [
							const SizedBox(width: 250, child: ColoredBox(color: Colors.white)),
							ColoredBox(color: Colors.grey[600]!, child: SizedBox(width: 1)),
							Expanded(
								child: ColoredBox(
									color: Colors.white,
									child: Align(
										alignment: Alignment.topLeft,
										child: Padding(
											padding: const EdgeInsets.all(12),
											child: Text(path.root, style: const TextStyle(fontSize: 13, color: Colors.black)),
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
