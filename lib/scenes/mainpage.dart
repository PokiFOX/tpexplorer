import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/directory.dart' as logic;
import 'package:tpexplorer/scenes/detail.dart' as scenes;
import 'package:tpexplorer/scenes/tabctrl.dart' as scenes;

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
		return Scaffold(
			backgroundColor: Colors.grey[200],
			body: Padding(
				padding: const EdgeInsets.only(top: 8),
				child: Column(
					children: [
						const scenes.TabCtrlWidget(),
						Expanded(
							child: IndexedStack(
								index: current,
								children: [
									for (final tab in logic.tabs) scenes.DetailPage(key: ValueKey(tab), path: tab),
								],
							),
						),
					],
				),
			),
		);
	}
}
