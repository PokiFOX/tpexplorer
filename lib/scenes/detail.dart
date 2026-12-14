import 'package:flutter/material.dart';

import 'package:tpexplorer/logic/directory.dart' as logic;
import 'package:tpexplorer/scenes/action.dart' as scenes;
import 'package:tpexplorer/scenes/navigator.dart' as scenes;
import 'package:tpexplorer/scenes/folder.dart' as scenes;
import 'package:tpexplorer/scenes/files.dart' as scenes;

class DetailPage extends StatelessWidget {
	const DetailPage({super.key, required this.path});

	final logic.Directory path;

	@override
	Widget build(BuildContext context) {
		return Column(
			children: [
				scenes.NavigatorWidget(),
				Divider(height: 1, color: Colors.grey[400]!,),
				scenes.ActionWidget(),
				Divider(height: 1, color: Colors.grey[400]!,),
				Expanded(
					child: Row(
						children: [
							if (logic.viewShow[logic.ViewShow.navigation.index]) scenes.FolderWidget(),
							if (logic.viewShow[logic.ViewShow.navigation.index]) VerticalDivider(width: 1, color: Colors.grey[400]!,),
							scenes.FilesWidget(path: path),
						],
					),
				),
			],
		);
	}
}
