import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:tpexplorer/logic/directory.dart' as logic;
import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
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

	@override
	Widget build(BuildContext context) {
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
						onTap: () {},
						child: Icon(Icons.content_cut, size: 18, color: Colors.grey[600]!,),
					),
					const SizedBox(width: 8),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(Icons.content_copy, size: 18, color: Colors.grey[600]!,),
					),
					const SizedBox(width: 8),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(Icons.content_paste, size: 18, color: Colors.grey[600]!,),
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
							viewItem(const Icon(Icons.sort_by_alpha, size: 16), '名称', logic.sortField == logic.SortField.name, false, () {
								logic.sortField = logic.SortField.name;
								selectView();
							}),
							viewItem(const Icon(Icons.edit_calendar, size: 16), '修改日期', logic.sortField == logic.SortField.modified, false, () {
								logic.sortField = logic.SortField.modified;
								selectView();
							}),
							viewItem(const Icon(Icons.category, size: 16), '类型', logic.sortField == logic.SortField.type, false, () {
								logic.sortField = logic.SortField.type;
								selectView();
							}),
							SubmenuButton(
								style: viewItemStyle(),
								menuStyle: viewMenuStyle(AlignmentDirectional.topEnd),
								leadingIcon: viewMark(logic.sortField == logic.SortField.size || logic.sortField == logic.SortField.created || logic.sortField == logic.SortField.author || logic.sortField == logic.SortField.tag || logic.sortField == logic.SortField.title, false),
								submenuIcon: const WidgetStatePropertyAll(Icon(Icons.chevron_right, size: 18, color: Colors.black)),
								menuChildren: [
									viewItem(const Icon(Icons.straighten, size: 16), '大小', logic.sortField == logic.SortField.size, false, () {
										logic.sortField = logic.SortField.size;
										selectView();
									}),
									viewItem(const Icon(Icons.calendar_today, size: 16), '创建日期', logic.sortField == logic.SortField.created, false, () {
										logic.sortField = logic.SortField.created;
										selectView();
									}),
									viewItem(const Icon(Icons.person, size: 16), '作者', logic.sortField == logic.SortField.author, false, () {
										logic.sortField = logic.SortField.author;
										selectView();
									}),
									viewItem(const Icon(Icons.label, size: 16), '标记', logic.sortField == logic.SortField.tag, false, () {
										logic.sortField = logic.SortField.tag;
										selectView();
									}),
									viewItem(const Icon(Icons.title, size: 16), '标题', logic.sortField == logic.SortField.title, false, () {
										logic.sortField = logic.SortField.title;
										selectView();
									}),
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
							viewItem(const Icon(Icons.arrow_upward, size: 16), '递增', logic.sortOrder == logic.SortOrder.ascending, false, () {
								logic.sortOrder = logic.SortOrder.ascending;
								selectView();
							}),
							viewItem(const Icon(Icons.arrow_downward, size: 16), '递减', logic.sortOrder == logic.SortOrder.descending, false, () {
								logic.sortOrder = logic.SortOrder.descending;
								selectView();
							}),
							Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
							SubmenuButton(
								style: viewItemStyle(),
								menuStyle: viewMenuStyle(AlignmentDirectional.topEnd),
								leadingIcon: viewMark(false, false),
								submenuIcon: const WidgetStatePropertyAll(Icon(Icons.chevron_right, size: 18, color: Colors.black)),
								menuChildren: [
									viewItem(const Icon(Icons.sort_by_alpha, size: 16), '名称', logic.groupField == logic.SortField.name, false, () {
										logic.groupField = logic.groupField == logic.SortField.name ? null : logic.SortField.name;
										selectView();
									}),
									viewItem(const Icon(Icons.edit_calendar, size: 16), '修改日期', logic.groupField == logic.SortField.modified, false, () {
										logic.groupField = logic.groupField == logic.SortField.modified ? null : logic.SortField.modified;
										selectView();
									}),
									viewItem(const Icon(Icons.category, size: 16), '类型', logic.groupField == logic.SortField.type, false, () {
										logic.groupField = logic.groupField == logic.SortField.type ? null : logic.SortField.type;
										selectView();
									}),
									viewItem(const Icon(Icons.straighten, size: 16), '大小', logic.groupField == logic.SortField.size, false, () {
										logic.groupField = logic.groupField == logic.SortField.size ? null : logic.SortField.size;
										selectView();
									}),
									viewItem(const Icon(Icons.calendar_today, size: 16), '创建日期', logic.groupField == logic.SortField.created, false, () {
										logic.groupField = logic.groupField == logic.SortField.created ? null : logic.SortField.created;
										selectView();
									}),
									viewItem(const Icon(Icons.person, size: 16), '作者', logic.groupField == logic.SortField.author, false, () {
										logic.groupField = logic.groupField == logic.SortField.author ? null : logic.SortField.author;
										selectView();
									}),
									viewItem(const Icon(Icons.label, size: 16), '标记', logic.groupField == logic.SortField.tag, false, () {
										logic.groupField = logic.groupField == logic.SortField.tag ? null : logic.SortField.tag;
										selectView();
									}),
									viewItem(const Icon(Icons.title, size: 16), '标题', logic.groupField == logic.SortField.title, false, () {
										logic.groupField = logic.groupField == logic.SortField.title ? null : logic.SortField.title;
										selectView();
									}),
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
								viewItem(const Icon(Icons.view_comfy, size: 16), '超大图标', logic.viewMode == logic.ViewMode.extralarge, false, () {
									logic.viewMode = logic.ViewMode.extralarge;
									selectView();
								}),
								viewItem(const Icon(Icons.view_module, size: 16), '大图标', logic.viewMode == logic.ViewMode.large, false, () {
									logic.viewMode = logic.ViewMode.large;
									selectView();
								}),
								viewItem(const Icon(Icons.grid_view, size: 16), '中图标', logic.viewMode == logic.ViewMode.medium, false, () {
									logic.viewMode = logic.ViewMode.medium;
									selectView();
								}),
								viewItem(const Icon(Icons.apps, size: 16), '小图标', logic.viewMode == logic.ViewMode.small, false, () {
									logic.viewMode = logic.ViewMode.small;
									selectView();
								}),
								viewItem(const Icon(Icons.view_list, size: 16), '列表', logic.viewMode == logic.ViewMode.list, false, () {
									logic.viewMode = logic.ViewMode.list;
									selectView();
								}),
								viewItem(const Icon(Icons.table_rows, size: 16), '详细信息', logic.viewMode == logic.ViewMode.details, false, () {
									logic.viewMode = logic.ViewMode.details;
									selectView();
								}),
								viewItem(const Icon(Icons.view_agenda, size: 16), '平铺', logic.viewMode == logic.ViewMode.tiles, false, () {
									logic.viewMode = logic.ViewMode.tiles;
									selectView();
								}),
								viewItem(const Icon(Icons.view_stream, size: 16), '内容', logic.viewMode == logic.ViewMode.content, false, () {
									logic.viewMode = logic.ViewMode.content;
									selectView();
								}),
								Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
								viewItem(const Icon(Icons.vertical_split, size: 16), '详细信息窗格', logic.viewPane == logic.ViewPane.details, false, () {
									logic.viewPane = logic.viewPane == logic.ViewPane.details ? logic.ViewPane.none : logic.ViewPane.details;
									selectView();
								}),
								viewItem(const Icon(Icons.preview, size: 16), '预览窗格', logic.viewPane == logic.ViewPane.preview, false, () {
									logic.viewPane = logic.viewPane == logic.ViewPane.preview ? logic.ViewPane.none : logic.ViewPane.preview;
									selectView();
								}),
								Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
								SubmenuButton(
									style: viewItemStyle(),
									menuStyle: viewMenuStyle(AlignmentDirectional.topEnd),
									leadingIcon: viewMark(false, false),
									submenuIcon: const WidgetStatePropertyAll(Icon(Icons.chevron_right, size: 18, color: Colors.black)),
									menuChildren: <Widget>[
										viewItem(const Icon(Icons.view_sidebar, size: 16), '导航窗格', logic.viewShow[logic.ViewShow.navigation.index], true, () {
											final int index = logic.ViewShow.navigation.index;
											logic.viewShow[index] = !logic.viewShow[index];
											selectView();
										}),
										Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
										viewItem(const Icon(Icons.view_compact, size: 16), '紧凑视图', logic.viewShow[logic.ViewShow.compact.index], true, () {
											final int index = logic.ViewShow.compact.index;
											logic.viewShow[index] = !logic.viewShow[index];
											selectView();
										}),
										Divider(height: 1, thickness: 1, color: Colors.grey[400]!),
										viewItem(const Icon(Icons.check_box_outlined, size: 16), '项目复选框', logic.viewShow[logic.ViewShow.checkbox.index], true, () {
											final int index = logic.ViewShow.checkbox.index;
											logic.viewShow[index] = !logic.viewShow[index];
											selectView();
										}),
										viewItem(const Icon(Icons.extension, size: 16), '文件扩展名', logic.viewShow[logic.ViewShow.fileextension.index], true, () {
											final int index = logic.ViewShow.fileextension.index;
											logic.viewShow[index] = !logic.viewShow[index];
											selectView();
										}),
										viewItem(const Icon(Icons.visibility_off, size: 16), '隐藏的项目', logic.viewShow[logic.ViewShow.hidden.index], true, () {
											final int index = logic.ViewShow.hidden.index;
											logic.viewShow[index] = !logic.viewShow[index];
											selectView();
										}),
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

	void selectView() {
		setState(() {});
		callback(tapah.SceneID.mainpage, tapah.EventType.view);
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
