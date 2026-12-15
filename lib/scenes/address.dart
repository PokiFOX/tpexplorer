import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/logic/entity.dart' as logic;
import 'package:tpexplorer/widgets/button.dart' as widgets;

class AddressWidget extends StatefulWidget {
	const AddressWidget({super.key});

	@override
	State<AddressWidget> createState() => AddressState();
}

class AddressState extends State<AddressWidget> with tapah.Callback {
	final TextEditingController controller = TextEditingController();
	final FocusNode focus = FocusNode();
	bool editing = false;
	String editingPath = '';

	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.address);
	}

	@override
	void didUpdateWidget(AddressWidget oldWidget) {
		super.didUpdateWidget(oldWidget);
		final logic.Entity? directory = logic.current ?? (logic.tabs.isEmpty ? null : logic.tabs.first);
		if (editing && (directory == null || directory.root != editingPath)) editing = false;
	}

	@override
	void dispose() {
		controller.dispose();
		focus.dispose();
		uninitCallback();
		super.dispose();
	}

	void edit() {
		final logic.Entity? directory = logic.current ?? (logic.tabs.isEmpty ? null : logic.tabs.first);
		if (directory == null) return;
		editingPath = directory.root;
		controller.text = directory.root;
		setState(() => editing = true);
		WidgetsBinding.instance.addPostFrameCallback((_) {
			if (!mounted || editing == false) return;
			focus.requestFocus();
			controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length);
		});
	}

	void submit(String text) {
		final logic.Entity? directory = logic.current ?? (logic.tabs.isEmpty ? null : logic.tabs.first);
		if (directory == null) return;
		final List<logic.Entity> crumbs = directory.segments(text);
		setState(() => editing = false);
		if (crumbs.isEmpty) return;
		final logic.Entity target = crumbs.last;
		if (target.root == directory.root) return;
		directory.open(target);
	}

	@override
	Widget build(BuildContext context) {
		final logic.Entity? directory = logic.current ?? (logic.tabs.isEmpty ? null : logic.tabs.first);
		final bool typing = editing && directory != null && directory.root == editingPath;
		final List<logic.Entity> crumbs = directory == null || typing ? <logic.Entity>[] : directory.segments();
		return Container(
			height: 36,
			decoration: BoxDecoration(
				color: Colors.white,
				borderRadius: BorderRadius.circular(4),
				border: Border.all(color: Colors.grey[50]!,),
			),
			child: Padding(
				padding: const EdgeInsets.symmetric(horizontal: 10),
				child: Row(
					children: [
						directory?.icon ?? const SizedBox(width: 18, height: 18),
						const SizedBox(width: 6),
						Expanded(
							child: typing ? Center(
								child: Focus(
									onKeyEvent: (FocusNode node, KeyEvent event) {
										if (event is! KeyDownEvent || event.logicalKey != LogicalKeyboardKey.escape) return KeyEventResult.ignored;
										setState(() => editing = false);
										return KeyEventResult.handled;
									},
									child: TextField(
										controller: controller,
										focusNode: focus,
										onSubmitted: submit,
										cursorHeight: 16,
										style: const TextStyle(
											fontSize: 13,
											height: 1,
											leadingDistribution: TextLeadingDistribution.even,
										),
										strutStyle: const StrutStyle(
											fontSize: 13,
											height: 1,
											forceStrutHeight: true,
											leadingDistribution: TextLeadingDistribution.even,
										),
										decoration: const InputDecoration(
											isCollapsed: true,
											border: InputBorder.none,
											contentPadding: EdgeInsets.zero,
										),
									),
								),
							) : GestureDetector(
								behavior: HitTestBehavior.opaque,
								onTap: edit,
								child: SingleChildScrollView(
									scrollDirection: Axis.horizontal,
									child: Row(
										children: [
											for (int index = 0; index < crumbs.length; index++) ...[
												if (index > 0) Icon(Icons.chevron_right, size: 16, color: Colors.grey[600]),
												widgets.MaterialButton(
													color: Colors.white,
													padding: const EdgeInsets.symmetric(horizontal: 4),
													onTap: () {
														if (directory == null || crumbs[index].root == directory.root) return;
														directory.open(crumbs[index]);
													},
													child: Text(
														crumbs[index].title.isNotEmpty ? crumbs[index].title : (crumbs[index].root == '/' ? '/' : crumbs[index].root.split('/').last),
														maxLines: 1,
														style: const TextStyle(fontSize: 13, color: Colors.black),
													),
												),
											],
										],
									),
								),
							),
						),
					],
				),
			),
		);
	}
}
