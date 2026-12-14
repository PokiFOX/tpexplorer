import 'package:flutter/material.dart';

import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/scenes/action.dart' as scenes;
import 'package:tpexplorer/scenes/navigator.dart' as scenes;
import 'package:tpexplorer/scenes/folder.dart' as scenes;
import 'package:tpexplorer/scenes/fileinfo/files.dart' as scenes;

class DetailPage extends StatelessWidget {
	const DetailPage({super.key});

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
							scenes.FilesWidget(),
						],
					),
				),
			],
		);
	}
}
