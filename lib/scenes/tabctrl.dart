import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/logic/entity.dart' as logic;
import 'package:tpexplorer/widgets/foldericon.dart' as widgets;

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
		return Padding(
			padding: const EdgeInsets.only(left: 8, right: 8,),
			child: ColoredBox(
				color: Colors.grey[200]!,
				child: SizedBox(
					height: 40,
					child: Row(
						children: [
								for (var index = 0; index < logic.tabs.length; index++) GestureDetector(
									onTap: () {
										if (logic.current == logic.tabs[index]) return;
										logic.current = logic.tabs[index];
										callback(tapah.SceneID.mainpage, tapah.EventType.selectfolder);
									},
								child: DecoratedBox(
									decoration: BoxDecoration(
										color: logic.tabs[index] == logic.current ? Colors.white : Colors.grey[100],
										borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
									),
									child: Padding(
										padding: const EdgeInsets.only(left: 10, right: 10,),
										child: Row(
											children: [
												logic.tabs[index].root.isEmpty ? const Icon(Icons.folder_outlined, size: 16, color: Colors.black) : widgets.FolderIcon(path: logic.tabs[index].root),
												const SizedBox(width: 6),
												Center(
													child: Text(logic.tabs[index].title.isNotEmpty ? logic.tabs[index].title : logic.tabs[index].pathlist().last, style: const TextStyle(fontSize: 13, color: Colors.black)),
												),
													if (logic.tabs.length > 1) IconButton(
														onPressed: () {
															if (logic.tabs.length == 1) return;
															final logic.Entity removed = logic.tabs.removeAt(index);
															if (logic.current == removed) logic.current = logic.tabs[logic.tabs.length - 1];
															callback(tapah.SceneID.mainpage, tapah.EventType.selectfolder);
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
										final logic.Entity tab = logic.Entity();
										logic.tabs.add(tab);
										logic.current = tab;
										callback(tapah.SceneID.mainpage, tapah.EventType.selectfolder);
									},
								padding: EdgeInsets.zero,
								constraints: const BoxConstraints.tightFor(width: 32, height: 32),
								icon: const Icon(Icons.add, size: 16, color: Colors.black),
							),
						],
					),
				),
			),
		);
	}
}
