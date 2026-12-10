import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/directory.dart' as logic;

class TabCtrlWidget extends StatefulWidget {
	const TabCtrlWidget({super.key});

	@override
	State<TabCtrlWidget> createState() => TabCtrlState();
}

class TabCtrlState extends State<TabCtrlWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.tabctrl);
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return ColoredBox(
			color: const Color(0xFFF3F3F3),
			child: SizedBox(
				height: 40,
				child: Row(
					children: [
						for (var index = 0; index < logic.tabs.length; index++) GestureDetector(
							onTap: () {
								setState(() {
									logic.current = logic.tabs[index];
								});
							},
							child: DecoratedBox(
								decoration: BoxDecoration(
									color: logic.tabs[index] == logic.current ? Colors.white : Colors.grey[200],
									borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
								),
								child: Padding(
									padding: const EdgeInsets.only(left: 10, right: 10,),
									child: Row(
										children: [
											Center(
												child: Text(logic.tabs[index].root, style: const TextStyle(fontSize: 13, color: Colors.black)),
											),
											if (logic.tabs.length > 1) IconButton(
												onPressed: () {
													if (logic.tabs.length == 1) return;
													setState(() {
														final logic.Directory removed = logic.tabs.removeAt(index);
														if (logic.current == removed) {
															logic.current = logic.tabs[logic.current == removed ? logic.tabs.length - 1 : index];
														}
													});
												},
												padding: EdgeInsets.zero,
												constraints: const BoxConstraints.tightFor(width: 28, height: 28),
												icon: const Icon(Icons.close, size: 14, color: Colors.black),
											),
										],
									),
								),
							),
						),
						IconButton(
							onPressed: () {
								setState(() {
									final logic.Directory tab = logic.Directory();
									logic.tabs.add(tab);
									logic.current = tab;
								});
							},
							padding: EdgeInsets.zero,
							constraints: const BoxConstraints.tightFor(width: 32, height: 32),
							icon: const Icon(Icons.add, size: 16, color: Colors.black),
						),
					],
				),
			),
		);
	}
}
