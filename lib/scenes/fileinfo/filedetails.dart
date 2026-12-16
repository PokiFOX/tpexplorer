import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:tpexplorer/tapah/function.dart' as tapah;
import 'package:tpexplorer/logic/entity.dart' as logic;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/logic/button/sort.dart' as logic;
import 'package:tpexplorer/widgets/button.dart' as widgets;
import 'package:tpexplorer/widgets/foldericon.dart' as widgets;

class FileDetailsWidget extends StatefulWidget {
	const FileDetailsWidget({super.key});

	@override
	State<FileDetailsWidget> createState() => FileDetailsState();
}

class FileDetailsState extends State<FileDetailsWidget> {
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
	void didUpdateWidget(FileDetailsWidget oldWidget) {
		super.didUpdateWidget(oldWidget);
		showFiles();
	}

	@override
	Widget build(BuildContext context) {
		return Column(
			children: [
				Container(
					height: 32,
					padding: const EdgeInsets.only(left: 32),
					decoration: BoxDecoration(
						color: Colors.white,
						border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
					),
					child: Row(
						crossAxisAlignment: CrossAxisAlignment.stretch,
						children: [
							headerCell('名称', 220, line: true, sorted: logic.sortField == logic.SortField.name, onTap: () => logic.sortColumn(logic.SortField.name)),
							headerCell('修改日期', 170, pad: true, line: true, sorted: logic.sortField == logic.SortField.modified, onTap: () => logic.sortColumn(logic.SortField.modified)),
							headerCell('类型', 150, pad: true, line: true, sorted: logic.sortField == logic.SortField.type, onTap: () => logic.sortColumn(logic.SortField.type)),
							headerCell('大小', 110, pad: true, end: true, line: true, sorted: logic.sortField == logic.SortField.size, onTap: () => logic.sortColumn(logic.SortField.size)),
							headerCell('', 0, expand: true),
						],
					),
				),
				Expanded(
					child: Stack(
						children: [
							Positioned.fill(
								child: GestureDetector(
									behavior: HitTestBehavior.opaque,
									onTap: clearChosen,
								),
							),
							ListView.builder(
								itemCount: files.length,
								itemBuilder: (BuildContext context, int index) {
									final logic.Entity entity = files[index];
									final bool chosen = folder().picked.contains(entity.root);
									return SizedBox(
										height: 32,
										child: widgets.MaterialButton(
											color: Colors.transparent,
											padding: const EdgeInsets.only(left: 8),
											selected: chosen,
											onTap: () => choose(entity),
											onDoubleTap: entity.type == logic.DirectoryType.folder ? () {
												(logic.current ?? logic.tabs.first).open(entity);
											} : null,
											child: Row(
												children: [
													entity.icon ?? widgets.FolderIcon(path: entity.root, size: 16),
													const SizedBox(width: 8),
													cell(entity.title, 220),
													cell(tapah.dateText(entity.modified), 170, pad: true),
													cell(kindText(entity), 150, pad: true),
													cell(entity.type == logic.DirectoryType.folder ? '' : tapah.sizeText(entity.size), 110, pad: true, end: true),
													cell('', 0, expand: true),
												],
											),
										),
									);
								},
							),
						],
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

	String kindText(logic.Entity entity) {
		if (entity.kind.isNotEmpty) return entity.kind;
		if (entity.type == logic.DirectoryType.folder) return '文件夹';
		final int dot = entity.title.lastIndexOf('.');
		if (dot <= 0 || dot == entity.title.length - 1) return '';
		return entity.title.substring(dot + 1).toUpperCase();
	}

	Widget headerCell(String title, double width, {bool expand = false, bool end = false, bool pad = false, bool line = false, bool sorted = false, VoidCallback? onTap}) {
		Widget body = Stack(
			alignment: Alignment.center,
			children: [
				Align(
					alignment: end ? Alignment.centerRight : Alignment.centerLeft,
					child: Padding(
						padding: EdgeInsets.only(left: pad ? 12 : 0, right: line ? 16 : 0),
						child: Row(
							mainAxisSize: MainAxisSize.min,
							children: [
								Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.black))),
								if (sorted) Icon(logic.sortOrder == logic.SortOrder.ascending ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 14, color: Colors.grey[600]),
							],
						),
					),
				),
				if (line) Align(
					alignment: Alignment.centerRight,
					child: Container(width: 1, height: 14, color: const Color(0xFFD0D0D0)),
				),
			],
		);
		if (onTap != null) {
			body = widgets.MaterialButton(
				color: Colors.white,
				padding: EdgeInsets.zero,
				onTap: onTap,
				child: body,
			);
		}
		if (expand) return Expanded(child: body);
		return SizedBox(width: width, child: body);
	}

	Widget cell(String title, double width, {bool expand = false, bool end = false, bool pad = false}) {
		final Widget text = Padding(
			padding: EdgeInsets.only(left: pad ? 12 : 0, right: 16),
			child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: end ? TextAlign.right : TextAlign.left, style: const TextStyle(fontSize: 12, color: Colors.black)),
		);
		if (expand) return Expanded(child: text);
		return SizedBox(width: width, child: text);
	}
}
