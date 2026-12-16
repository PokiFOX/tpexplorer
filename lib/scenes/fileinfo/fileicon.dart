import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:tpexplorer/logic/entity.dart' as logic;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/widgets/button.dart' as widgets;
import 'package:tpexplorer/widgets/foldericon.dart' as widgets;

class FileIconWidget extends StatefulWidget {
	const FileIconWidget({super.key, required this.size});

	final logic.ViewMode size;

	@override
	State<FileIconWidget> createState() => FileIconState();
}

class FileIconState extends State<FileIconWidget> {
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
	void didUpdateWidget(FileIconWidget oldWidget) {
		super.didUpdateWidget(oldWidget);
		showFiles();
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

	double iconSide() {
		switch (widget.size) {
			case logic.ViewMode.extralarge:
				return 96;
			case logic.ViewMode.large:
				return 64;
			case logic.ViewMode.medium:
				return 40;
			case logic.ViewMode.small:
				return 16;
			default:
				return 40;
		}
	}

	@override
	Widget build(BuildContext context) {
		final bool small = widget.size == logic.ViewMode.small;
		final double side = iconSide();
		return Stack(
			children: [
				Positioned.fill(
					child: GestureDetector(
						behavior: HitTestBehavior.opaque,
						onTap: clearChosen,
					),
				),
				GridView.builder(
					padding: const EdgeInsets.all(12),
					gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
						maxCrossAxisExtent: small ? 220 : side + 48,
						mainAxisExtent: small ? 36 : side + 68,
						mainAxisSpacing: 4,
						crossAxisSpacing: 4,
					),
					itemCount: files.length,
					itemBuilder: (BuildContext context, int index) {
						final logic.Entity entity = files[index];
						final bool chosen = folder().picked.contains(entity.root);
						return widgets.MaterialButton(
							color: Colors.transparent,
							padding: EdgeInsets.symmetric(horizontal: small ? 8 : 6, vertical: small ? 4 : 8),
							selected: chosen,
							onTap: () => choose(entity),
							onDoubleTap: entity.type == logic.DirectoryType.folder ? () {
								(logic.current ?? logic.tabs.first).open(entity);
							} : null,
							child: small ? Row(
								children: [
									entity.type == logic.DirectoryType.network ? Icon(Icons.computer, size: side) : widgets.FolderIcon(path: entity.root, size: side),
									const SizedBox(width: 8),
									Expanded(
										child: Text(entity.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.black)),
									),
								],
							) : Column(
								children: [
									entity.type == logic.DirectoryType.network ? Icon(Icons.computer, size: side) : widgets.FolderIcon(path: entity.root, size: side),
									const SizedBox(height: 6),
									Expanded(
										child: Text(entity.title, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, height: 1.2, color: Colors.black)),
									),
								],
							),
						);
					},
				),
			],
		);
	}
}
