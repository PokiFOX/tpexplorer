import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/tapah/function.dart' as tapah;
import 'package:tpexplorer/logic/entity.dart' as logic;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/widgets/button.dart' as widgets;

class FolderWidget extends StatefulWidget {
	const FolderWidget({super.key});

	@override
	State<FolderWidget> createState() => FolderState();
}

class FolderState extends State<FolderWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.folder);
		loadPlaces();
	}

	Future<void> loadPlaces() async {
		await tapah.getFavoriteFolders();
		await logic.getLocations();
		if (!mounted) return;
		callback(tapah.SceneID.mainpage, tapah.EventType.selectfolder);
	}

	bool selected(logic.Entity entry) {
		final logic.Entity directory = logic.current ?? logic.tabs.first;
		if (directory.type != entry.type) return false;
		if (entry.root.isNotEmpty) return directory.root == entry.root;
		if (entry.title.isNotEmpty) return directory.title == entry.title;
		return true;
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return ColoredBox(
			color: Colors.white,
			child: SizedBox(
			width: 250,
			child: ListView(
				padding: const EdgeInsets.symmetric(horizontal: 2),
				children: [
					const SizedBox(height: 10),
					for (final logic.Entity entry in logic.sidebars) if (entry.type == logic.DirectoryType.group) Padding(
						padding: const EdgeInsets.only(top: 10),
						child: Row(
							children: [
								const SizedBox(width: 10),
								Text(entry.title, style: TextStyle(fontSize: 13, color: Colors.grey[400])),
							],
						),
					) else widgets.MaterialButton(
						padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
						selected: selected(entry),
						onTap: () => (logic.current ?? logic.tabs.first).open(entry, sidebar: true),
						child: Row(
							children: [
								entry.icon ?? const SizedBox(width: 18, height: 18),
								const SizedBox(width: 8),
								Expanded(
									child: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Colors.black)),
								),
							],
						),
					),
				],
			),
			),
		);
	}

}

