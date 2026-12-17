import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/logic/entity.dart' as logic;
import 'package:tpexplorer/logic/task.dart' as logic;
import 'package:tpexplorer/logic/button/sort.dart' as logic;
import 'package:tpexplorer/logic/button/view.dart' as logic;
import 'package:tpexplorer/widgets/button.dart' as widgets;

class ActionWidget extends StatefulWidget {
	const ActionWidget({super.key});

	@override
	State<ActionWidget> createState() => ActionState();
}

class ActionState extends State<ActionWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.action);
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	Future<void> paste() async {
		final folder = (logic.current ?? logic.tabs.first).place ?? (logic.current ?? logic.tabs.first);
		if (logic.taskQueue.entities.isEmpty || folder.root.isEmpty) return;
		bool clash = false;
		for (final logic.Entity entity in logic.taskQueue.entities) {
			if (entity.root.isEmpty) continue;
			final String name = entity.root.split('/').last;
			final String target = folder.root == '/' ? '/$name' : '${folder.root}/$name';
			final FileSystemEntityType kind = await FileSystemEntity.type(target, followLinks: false);
			if (kind != FileSystemEntityType.notFound) clash = true;
		}
		if (clash) {
			if (mounted == false) return;
			final String? choice = await showDialog<String>(
				context: context,
				builder: (BuildContext dialogContext) {
					return AlertDialog(
						title: const Text('目标已存在'),
						actions: [
							TextButton(onPressed: () => Navigator.pop(dialogContext, 'overwrite'), child: const Text('覆盖')),
							TextButton(onPressed: () => Navigator.pop(dialogContext, 'replace'), child: const Text('替换')),
							TextButton(onPressed: () => Navigator.pop(dialogContext, 'cancel'), child: const Text('取消')),
						],
					);
				},
			);
			if (choice == null || choice == 'cancel') return;
			if (choice == 'replace') {
				logic.taskQueue.replace(folder.root);
				return;
			}
		}
		logic.taskQueue.add(folder.root);
	}

	@override
	Widget build(BuildContext context) {
		final folder = (logic.current ?? logic.tabs.first).place ?? (logic.current ?? logic.tabs.first);
		final Color clipColor = folder.picked.isNotEmpty ? Colors.black : Colors.grey[600]!;
		final Color pasteColor = logic.taskQueue.entities.isNotEmpty && folder.root.isNotEmpty ? Colors.black : Colors.grey[600]!;
		return Container(
			height: 50,
			color: Colors.white,
			child: Row(
				children: [
					const SizedBox(width: 10),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.add_circle_outline, size: 18),
								SizedBox(width: 4),
								Text('新建', style: TextStyle(fontSize: 13, color: Colors.black)),
								SizedBox(width: 4),
								Icon(Icons.keyboard_arrow_down, size: 12, color: Colors.grey),
							],
						),
					),
					const SizedBox(width: 10),
					VerticalDivider(width: 1, color: Colors.grey[400]!,),
					const SizedBox(width: 20),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: logic.taskQueue.cut,
						child: Icon(Icons.content_cut, size: 18, color: clipColor),
					),
					const SizedBox(width: 8),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: logic.taskQueue.copy,
						child: Icon(Icons.content_copy, size: 18, color: clipColor),
					),
					const SizedBox(width: 8),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: paste,
						child: Icon(Icons.content_paste, size: 18, color: pasteColor),
					),
					const SizedBox(width: 8),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(Icons.drive_file_rename_outline, size: 18, color: Colors.grey[600]!,),
					),
					const SizedBox(width: 8),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(Icons.share, size: 18, color: Colors.grey[600]!,),
					),
					const SizedBox(width: 8),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(Icons.delete, size: 18, color: Colors.grey[600]!,),
					),
					const SizedBox(width: 20),
					VerticalDivider(width: 1, color: Colors.grey[400]!,),
					const SizedBox(width: 20),
					MenuAnchor(
						style: viewMenuStyle(AlignmentDirectional.bottomStart),
						alignmentOffset: const Offset(0, 4),
						menuChildren: [
							viewItem(const Icon(Icons.sort_by_alpha, size: 16), '名称', logic.sortField == logic.SortField.name, false, logic.sortName),
							viewItem(const Icon(Icons.edit_calendar, size: 16), '修改日期', logic.sortField == logic.SortField.modified, false, logic.sortModified),
							viewItem(const Icon(Icons.category, size: 16), '类型', logic.sortField == logic.SortField.type, false, logic.sortType),
							SubmenuButton(
								style: viewItemStyle(),
								menuStyle: viewMenuStyle(AlignmentDirectional.topEnd),
								leadingIcon: viewMark(logic.sortField == logic.SortField.size || logic.sortField == logic.SortField.created || logic.sortField == logic.SortField.author || logic.sortField == logic.SortField.tag || logic.sortField == logic.SortField.title, false),
								submenuIcon: const WidgetStatePropertyAll(Icon(Icons.chevron_right, size: 18, color: Colors.black)),
								menuChildren: [
									viewItem(const Icon(Icons.straighten, size: 16), '大小', logic.sortField == logic.SortField.size, false, logic.sortSize),
									viewItem(const Icon(Icons.calendar_today, size: 16), '创建日期', logic.sortField == logic.SortField.created, false, logic.sortCreated),
									viewItem(const Icon(Icons.person, size: 16), '作者', logic.sortField == logic.SortField.author, false, logic.sortAuthor),
									viewItem(const Icon(Icons.label, size: 16), '标记', logic.sortField == logic.SortField.tag, false, logic.sortTag),
									viewItem(const Icon(Icons.title, size: 16), '标题', logic.sortField == logic.SortField.title, false, logic.sortTitle),
								],
								child: const Row(
									children: [
										Icon(Icons.more_horiz, size: 16),
										SizedBox(width: 4),
										Text('更多'),
									],
								),
							),
							Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
							viewItem(const Icon(Icons.arrow_upward, size: 16), '递增', logic.sortOrder == logic.SortOrder.ascending, false, logic.sortAscending),
							viewItem(const Icon(Icons.arrow_downward, size: 16), '递减', logic.sortOrder == logic.SortOrder.descending, false, logic.sortDescending),
							Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
							SubmenuButton(
								style: viewItemStyle(),
								menuStyle: viewMenuStyle(AlignmentDirectional.topEnd),
								leadingIcon: viewMark(false, false),
								submenuIcon: const WidgetStatePropertyAll(Icon(Icons.chevron_right, size: 18, color: Colors.black)),
								menuChildren: [
									viewItem(const Icon(Icons.sort_by_alpha, size: 16), '名称', logic.groupField == logic.SortField.name, false, logic.groupName),
									viewItem(const Icon(Icons.edit_calendar, size: 16), '修改日期', logic.groupField == logic.SortField.modified, false, logic.groupModified),
									viewItem(const Icon(Icons.category, size: 16), '类型', logic.groupField == logic.SortField.type, false, logic.groupType),
									viewItem(const Icon(Icons.straighten, size: 16), '大小', logic.groupField == logic.SortField.size, false, logic.groupSize),
									viewItem(const Icon(Icons.calendar_today, size: 16), '创建日期', logic.groupField == logic.SortField.created, false, logic.groupCreated),
									viewItem(const Icon(Icons.person, size: 16), '作者', logic.groupField == logic.SortField.author, false, logic.groupAuthor),
									viewItem(const Icon(Icons.label, size: 16), '标记', logic.groupField == logic.SortField.tag, false, logic.groupTag),
									viewItem(const Icon(Icons.title, size: 16), '标题', logic.groupField == logic.SortField.title, false, logic.groupTitle),
									Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
									viewItem(const Icon(Icons.block, size: 16), '(无)', logic.groupField == null, false, logic.groupNone),
								],
								child: const Row(
									children: [
										Icon(Icons.account_tree, size: 16),
										SizedBox(width: 4),
										Text('分组依据'),
									],
								),
							),
						],
						builder: (BuildContext context, MenuController controller, Widget? child) {
							return widgets.MaterialButton(
								padding: const EdgeInsets.all(8),
								onTap: () {
									if (controller.isOpen) {
										controller.close();
									} else {
										controller.open();
									}
								},
								child: Row(
									children: [
										Icon(CupertinoIcons.arrow_up_arrow_down, size: 18, color: Colors.grey[600]!),
										const SizedBox(width: 4),
										const Text('排序', style: TextStyle(fontSize: 13, color: Colors.black)),
										const SizedBox(width: 4),
										const Icon(Icons.keyboard_arrow_down, size: 12, color: Colors.grey),
									],
								),
							);
						},
					),
					const SizedBox(width: 10),
						MenuAnchor(
							style: viewMenuStyle(AlignmentDirectional.bottomStart),
							alignmentOffset: const Offset(0, 4),
							menuChildren: [
								viewItem(const Icon(Icons.view_comfy, size: 16), '超大图标', logic.viewMode == logic.ViewMode.extralarge, false, logic.viewExtralarge),
								viewItem(const Icon(Icons.view_module, size: 16), '大图标', logic.viewMode == logic.ViewMode.large, false, logic.viewLarge),
								viewItem(const Icon(Icons.grid_view, size: 16), '中图标', logic.viewMode == logic.ViewMode.medium, false, logic.viewMedium),
								viewItem(const Icon(Icons.apps, size: 16), '小图标', logic.viewMode == logic.ViewMode.small, false, logic.viewSmall),
								viewItem(const Icon(Icons.view_list, size: 16), '列表', logic.viewMode == logic.ViewMode.list, false, logic.viewList),
								viewItem(const Icon(Icons.table_rows, size: 16), '详细信息', logic.viewMode == logic.ViewMode.details, false, logic.viewDetails),
								viewItem(const Icon(Icons.view_agenda, size: 16), '平铺', logic.viewMode == logic.ViewMode.tiles, false, logic.viewTiles),
								viewItem(const Icon(Icons.view_stream, size: 16), '内容', logic.viewMode == logic.ViewMode.content, false, logic.viewContent),
								Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
								viewItem(const Icon(Icons.vertical_split, size: 16), '详细信息窗格', logic.viewPane == logic.ViewPane.details, false, logic.viewPaneDetails),
								viewItem(const Icon(Icons.preview, size: 16), '预览窗格', logic.viewPane == logic.ViewPane.preview, false, logic.viewPanePreview),
								Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
								SubmenuButton(
									style: viewItemStyle(),
									menuStyle: viewMenuStyle(AlignmentDirectional.topEnd),
									leadingIcon: viewMark(false, false),
									submenuIcon: const WidgetStatePropertyAll(Icon(Icons.chevron_right, size: 18, color: Colors.black)),
									menuChildren: <Widget>[
										viewItem(const Icon(Icons.view_sidebar, size: 16), '导航窗格', logic.viewShow[logic.ViewShow.navigation.index], true, logic.showNavigation),
										Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
										viewItem(const Icon(Icons.view_compact, size: 16), '紧凑视图', logic.viewShow[logic.ViewShow.compact.index], true, logic.showCompact),
										Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
										viewItem(const Icon(Icons.check_box_outlined, size: 16), '项目复选框', logic.viewShow[logic.ViewShow.checkbox.index], true, logic.showCheckbox),
										viewItem(const Icon(Icons.extension, size: 16), '文件扩展名', logic.viewShow[logic.ViewShow.fileextension.index], true, logic.showFileextension),
										viewItem(const Icon(Icons.visibility_off, size: 16), '隐藏的项目', logic.viewShow[logic.ViewShow.hidden.index], true, logic.showHidden),
									],
									child: const Row(
										children: [
											Icon(Icons.visibility, size: 16),
											SizedBox(width: 4),
											Text('显示'),
										],
									),
								),
							],
							builder: (BuildContext context, MenuController controller, Widget? child) {
								return widgets.MaterialButton(
									padding: const EdgeInsets.all(8),
									onTap: () {
										if (controller.isOpen) {
											controller.close();
										} else {
											controller.open();
										}
									},
									child: Row(
										children: [
											Icon(CupertinoIcons.bars, size: 18, color: Colors.grey[600]!),
											const SizedBox(width: 4),
											const Text('查看', style: TextStyle(fontSize: 13, color: Colors.black)),
											const SizedBox(width: 4),
											const Icon(Icons.keyboard_arrow_down, size: 12, color: Colors.grey),
										],
									),
								);
							},
						),
					const SizedBox(width: 20),
					VerticalDivider(width: 1, color: Colors.grey[400]!,),
					const SizedBox(width: 20),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(CupertinoIcons.ellipsis, size: 18, color: Colors.grey[600]!,),
					),
					Expanded(child: Container()),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Row(
							children: [
								Icon(CupertinoIcons.sidebar_right, size: 18, color: Colors.grey[600]!),
								SizedBox(width: 4),
								Text('预览', style: TextStyle(fontSize: 13, color: Colors.black)),
							],
						),
					),
					const SizedBox(width: 10),
				],
			),
		);
	}

	MenuStyle viewMenuStyle(AlignmentGeometry? alignment) {
		return MenuStyle(
			alignment: alignment,
			backgroundColor: const WidgetStatePropertyAll(Colors.white),
			surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
			elevation: const WidgetStatePropertyAll(6),
			shadowColor: const WidgetStatePropertyAll(Color(0x29000000)),
			shape: const WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6)))),
			padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 4)),
		);
	}

	ButtonStyle viewItemStyle() {
		return MenuItemButton.styleFrom(
			foregroundColor: Colors.black,
			iconColor: Colors.black,
			textStyle: const TextStyle(fontSize: 13),
			overlayColor: Colors.grey[200],
			padding: const EdgeInsets.symmetric(horizontal: 10),
			minimumSize: const Size(196, 32),
			tapTargetSize: MaterialTapTargetSize.shrinkWrap,
			visualDensity: VisualDensity.compact,
		);
	}

	Widget viewMark(bool selected, bool check) {
		return SizedBox(
			width: 16,
			height: 16,
			child: selected == false ? null : check ? const Icon(Icons.check, size: 16, color: Colors.black) : Center(
				child: Container(
					width: 5,
					height: 5,
					decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
				),
			),
		);
	}

	Widget viewItem(Icon icon, String title, bool selected, bool check, VoidCallback onTap) {
		return MenuItemButton(
			style: viewItemStyle(),
			leadingIcon: viewMark(selected, check),
			onPressed: onTap,
			child: Row(
				children: [
					icon,
					const SizedBox(width: 4),
					Text(title),
				],
			),
		);
	}
}
