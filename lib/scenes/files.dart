import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/directory.dart' as logic;

class FilesWidget extends StatefulWidget {
	const FilesWidget({super.key, required this.path});
	final logic.Directory path;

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
		return Expanded(
			child: ColoredBox(
				color: Colors.white,
				child: Align(
					alignment: Alignment.topLeft,
					child: Padding(
						padding: const EdgeInsets.all(12),
						child: Text(widget.path.root.isNotEmpty ? widget.path.root : widget.path.title, style: const TextStyle(fontSize: 13, color: Colors.black)),
					),
				),
			),
		);
	}
}
