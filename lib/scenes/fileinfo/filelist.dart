import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:tpexplorer/logic/entity.dart' as logic;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/widgets/button.dart' as widgets;
import 'package:tpexplorer/widgets/foldericon.dart' as widgets;

class FileListWidget extends StatefulWidget {
	const FileListWidget({super.key});

	@override
	State<FileListWidget> createState() => FileListState();
}

class FileListState extends State<FileListWidget> {
	List<logic.Entity> files = <logic.Entity>[];

	logic.Entity folder() {
		final logic.Entity tab = logic.current ?? logic.tabs.first;
		return tab.place ?? tab;
	}

	void choose(logic.Entity entity) {
		folder().pick(files, entity, command: HardwareKeyboard.instance.isMetaPressed, shift: HardwareKeyboard.instance.isShiftPressed);
		setState(() {});
	}

	void clearChosen() {
		folder().clearPick();
		setState(() {});
	}

	@override
	void initState() {
		super.initState();
		showFiles();
	}

	@override
	void didUpdateWidget(FileListWidget oldWidget) {
		super.didUpdateWidget(oldWidget);
		showFiles();
	}

	@override
	Widget build(BuildContext context) {
		const double rowHeight = 32;
		const double columnWidth = 220;
		return Stack(
			children: [
				Positioned.fill(
					child: GestureDetector(
						behavior: HitTestBehavior.opaque,
						onTap: clearChosen,
					),
				),
				Padding(
					padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
					child: LayoutBuilder(
						builder: (BuildContext context, BoxConstraints constraints) {
							final double height = constraints.maxHeight.isFinite ? constraints.maxHeight : rowHeight;
							int rows = (height / rowHeight).floor();
							if (rows < 1) rows = 1;
							final int columns = files.isEmpty ? 0 : (files.length + rows - 1) ~/ rows;
							return ListView.builder(
								scrollDirection: Axis.horizontal,
								itemCount: columns,
								itemBuilder: (BuildContext context, int column) {
									return SizedBox(
										width: columnWidth,
										child: Column(
											crossAxisAlignment: CrossAxisAlignment.stretch,
											children: [
												for (int row = 0; row < rows; row++) if (column * rows + row < files.length) SizedBox(
													height: rowHeight,
													child: fileRow(files[column * rows + row]),
												),
											],
										),
									);
								},
							);
						},
					),
				),
			],
		);
	}

	Future<void> showFiles() async {
		final logic.Entity directory = logic.current ?? logic.tabs.first;
		final String root = directory.root;
		if (directory.read == false) {
			if (files.isNotEmpty) {
				setState(() {
					files = <logic.Entity>[];
				});
			}
			await directory.load();
		}
		final logic.Entity shown = logic.current ?? logic.tabs.first;
		if (!mounted || shown != directory || directory.root != root) return;
			final bool hidden = logic.viewShow[logic.ViewShow.hidden.index];
			final String query = directory.search.toLowerCase();
			final logic.SortField field = logic.sortField;
			final logic.SortOrder order = logic.sortOrder;
			final List<logic.Entity> listed = <logic.Entity>[];
			for (final logic.Entity entity in directory.entities) {
				if (hidden == false && entity.title.startsWith('.')) continue;
				if (query.isNotEmpty && entity.title.toLowerCase().contains(query) == false) continue;
				listed.add(entity);
			}
		String entryKind(logic.Entity entity) {
			if (entity.kind.isNotEmpty) return entity.kind;
			final int dot = entity.title.lastIndexOf('.');
			if (dot <= 0 || dot == entity.title.length - 1) return '';
			return entity.title.substring(dot + 1).toLowerCase();
		}
		String entryTitle(logic.Entity entity) {
			if (entity.docTitle.isNotEmpty) return entity.docTitle;
			return entity.title;
		}
		listed.sort((logic.Entity a, logic.Entity b) {
			final bool aFolder = a.type == logic.DirectoryType.folder;
			final bool bFolder = b.type == logic.DirectoryType.folder;
			if (aFolder != bFolder) return aFolder ? -1 : 1;
			int result = 0;
			switch (field) {
				case logic.SortField.modified:
					result = a.modified.compareTo(b.modified);
				case logic.SortField.size:
					result = a.size.compareTo(b.size);
				case logic.SortField.type:
					result = entryKind(a).toLowerCase().compareTo(entryKind(b).toLowerCase());
				case logic.SortField.created:
					result = a.created.compareTo(b.created);
				case logic.SortField.author:
					result = a.author.toLowerCase().compareTo(b.author.toLowerCase());
				case logic.SortField.tag:
					result = a.tag.toLowerCase().compareTo(b.tag.toLowerCase());
				case logic.SortField.title:
					result = entryTitle(a).toLowerCase().compareTo(entryTitle(b).toLowerCase());
				default:
					result = 0;
			}
			if (result == 0) result = a.title.toLowerCase().compareTo(b.title.toLowerCase());
			if (order == logic.SortOrder.descending) return -result;
			return result;
		});
		folder().trimPick(listed);
		setState(() {
			files = listed;
		});
	}

	Widget fileRow(logic.Entity entity) {
		final bool chosen = folder().picked.contains(entity.root);
		return widgets.MaterialButton(
			color: Colors.transparent,
			padding: const EdgeInsets.symmetric(horizontal: 8),
			selected: chosen,
			onTap: () => choose(entity),
			onDoubleTap: entity.type == logic.DirectoryType.folder ? () {
				(logic.current ?? logic.tabs.first).open(entity);
			} : null,
			child: Row(
				children: [
					entity.icon ?? widgets.FolderIcon(path: entity.root, size: 16),
					const SizedBox(width: 8),
					Expanded(
						child: Text(entity.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.black)),
					),
				],
			),
		);
	}
}
