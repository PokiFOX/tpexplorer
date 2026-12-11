import 'package:flutter/material.dart';

import 'package:tpexplorer/logic/directory.dart' as logic;
import 'package:tpexplorer/scenes/action.dart' as scenes;
import 'package:tpexplorer/scenes/navigator.dart' as scenes;
import 'package:tpexplorer/scenes/folder.dart' as scenes;

class DetailPage extends StatelessWidget {
	const DetailPage({super.key, required this.path});

	final logic.Directory path;

	@override
	Widget build(BuildContext context) {
		return Column(
			children: [
				scenes.NavigatorWidget(),
				Divider(height: 1, color: Colors.grey[400]!,),
				const scenes.ActionWidget(),
				Divider(height: 1, color: Colors.grey[400]!,),
				Expanded(
					child: Row(
						children: [
							scenes.FolderWidget(),
							ColoredBox(color: Colors.grey[600]!, child: SizedBox(width: 1)),
							Expanded(
								child: ColoredBox(
									color: Colors.white,
									child: Align(
										alignment: Alignment.topLeft,
										child: Padding(
											padding: const EdgeInsets.all(12),
											child: Text(path.root.isNotEmpty ? path.root : path.title, style: const TextStyle(fontSize: 13, color: Colors.black)),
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
