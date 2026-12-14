import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/scenes/fileinfo/filecontent.dart' as scenes;
import 'package:tpexplorer/scenes/fileinfo/filedetails.dart' as scenes;
import 'package:tpexplorer/scenes/fileinfo/fileicon.dart' as scenes;
import 'package:tpexplorer/scenes/fileinfo/filelist.dart' as scenes;
import 'package:tpexplorer/scenes/fileinfo/filetiles.dart' as scenes;

class FilesWidget extends StatefulWidget {
	const FilesWidget({super.key});

	@override
	State<FilesWidget> createState() => FilesState();
}

class FilesState extends State<FilesWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.files);
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		final Widget child;
		switch (logic.viewMode) {
			case logic.ViewMode.extralarge:
			case logic.ViewMode.large:
			case logic.ViewMode.medium:
			case logic.ViewMode.small:
				child = scenes.FileIconWidget(size: logic.viewMode);
			case logic.ViewMode.list:
				child = const scenes.FileListWidget();
			case logic.ViewMode.details:
				child = const scenes.FileDetailsWidget();
			case logic.ViewMode.tiles:
				child = const scenes.FileTilesWidget();
			case logic.ViewMode.content:
				child = const scenes.FileContentWidget();
		}
		return Expanded(
			child: ColoredBox(
				color: Colors.white,
				child: child,
			),
		);
	}
}
