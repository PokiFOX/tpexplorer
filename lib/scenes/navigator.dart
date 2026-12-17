import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/entity.dart' as logic;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/logic/button/navigation.dart' as logic;
import 'package:tpexplorer/logic/task.dart' as logic;
import 'package:tpexplorer/widgets/button.dart' as widgets;
import 'package:tpexplorer/scenes/address.dart' as scenes;
import 'package:tpexplorer/scenes/search.dart' as scenes;

class NavigatorWidget extends StatefulWidget {
	const NavigatorWidget({super.key});

	@override
	State<NavigatorWidget> createState() => NavigatorState();
}

class NavigatorState extends State<NavigatorWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.navigator);
		WidgetsBinding.instance.addPostFrameCallback((_) {
			if (mounted) setState(() {});
		});
	}

	bool visibleBar() {
		final RenderObject? self = context.findRenderObject();
		if (self == null) return false;
		RenderObject? node = self;
		while (node != null) {
			final parent = node.parent;
			if (parent is RenderIndexedStack) {
				final int? index = parent.index;
				if (index == null) return false;
				int at = 0;
				RenderBox? child = parent.firstChild;
				RenderBox? shown;
				while (child != null) {
					if (at == index) shown = child;
					child = parent.childAfter(child);
					at += 1;
				}
				if (shown == null) return false;
				RenderObject? cursor = self;
				while (cursor != null) {
					if (identical(cursor, shown)) return true;
					cursor = cursor.parent;
				}
				return false;
			}
			node = parent;
		}
		return true;
	}

	void showTasks() {
		if (logic.taskQueue.tasks.isEmpty) return;
		logic.taskQueue.open = true;
		logic.taskQueue.held = true;
		tapah.EventManager().call(tapah.SceneID.none, tapah.EventType.task);
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	String placeName(logic.Entity entity) {
		if (entity.title.isNotEmpty) return entity.title;
		if (entity.root == '/') return '/';
		final int slash = entity.root.lastIndexOf('/');
		if (slash < 0 || slash == entity.root.length - 1) return entity.root;
		return entity.root.substring(slash + 1);
	}

	String toward(String action, logic.Entity? entity) {
		if (entity == null) return action;
		final String name = placeName(entity);
		if (name.isEmpty) return action;
		return '$action到 $name';
	}

	@override
	Widget build(BuildContext context) {
		final logic.Entity directory = logic.current ?? logic.tabs.first;
		final Color backColor = directory.canBack ? Colors.black : Colors.grey;
		final Color forwardColor = directory.canForward ? Colors.black : Colors.grey;
		final Color upColor = directory.canUp ? Colors.black : Colors.grey;
		final String backTip = directory.canBack ? toward('返回', directory.history[directory.historyIndex - 1]) : '';
		final String forwardTip = directory.canForward ? toward('前进', directory.history[directory.historyIndex + 1]) : '';
		final String upTip = directory.canUp ? toward('上移', directory.upPlace) : '';
		final bool visible = visibleBar();
		if (visible) {
			addCallback(tapah.EventType.task, () {
				if (mounted == false) return;
				setState(() {});
			});
		}
		final Color taskColor = logic.taskQueue.tasks.isNotEmpty ? Colors.black : Colors.grey;
		return Container(
			height: 50,
			color: Colors.grey[100],
			child: Padding(
				padding: EdgeInsets.symmetric(horizontal: 8),
				child: Row(
					children: [
						SizedBox(width: 10),
						Tooltip(
							message: backTip,
							child: widgets.MaterialButton(
								color: Colors.grey[100],
								padding: EdgeInsets.all(8),
								onTap: logic.back,
								child: Icon(CupertinoIcons.arrow_left, size: 18, color: backColor),
							),
						),
						SizedBox(width: 8),
						Tooltip(
							message: forwardTip,
							child: widgets.MaterialButton(
								color: Colors.grey[100],
								padding: EdgeInsets.all(8),
								onTap: logic.forward,
								child: Icon(CupertinoIcons.arrow_right, size: 18, color: forwardColor),
							),
						),
						SizedBox(width: 8),
						Tooltip(
							message: upTip,
							child: widgets.MaterialButton(
								color: Colors.grey[100],
								padding: EdgeInsets.all(8),
								onTap: logic.up,
								child: Icon(CupertinoIcons.arrow_up, size: 18, color: upColor),
							),
						),
						SizedBox(width: 8),
						Tooltip(
							message: '刷新',
							child: widgets.MaterialButton(
								color: Colors.grey[100],
								padding: EdgeInsets.all(8),
								onTap: logic.refresh,
								child: Icon(Icons.refresh, size: 18),
							),
						),
						SizedBox(width: 20),
						Expanded(child: scenes.AddressWidget(),),
						SizedBox(width: 20),
						scenes.SearchWidget(),
						SizedBox(width: 8),
						widgets.MaterialButton(
							key: visible ? logic.taskButtonKey : null,
							color: Colors.grey[100],
							padding: EdgeInsets.all(8),
							onTap: showTasks,
							child: Icon(Icons.assignment_outlined, size: 18, color: taskColor),
						),
						SizedBox(width: 10),
					],
				),
			),
		);
	}
}
