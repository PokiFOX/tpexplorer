import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:tpexplorer/logic/entity.dart' as logic;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/widgets/button.dart' as widgets;

class SearchWidget extends StatefulWidget {
	const SearchWidget({super.key});

	@override
	State<SearchWidget> createState() => SearchState();
}

class SearchState extends State<SearchWidget> with tapah.Callback {
	final TextEditingController controller = TextEditingController();
	String place = '';

	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.search);
		final logic.Entity directory = logic.current ?? logic.tabs.first;
		place = directory.root;
		controller.text = directory.search;
	}

	@override
	void didUpdateWidget(SearchWidget oldWidget) {
		super.didUpdateWidget(oldWidget);
		final logic.Entity directory = logic.current ?? logic.tabs.first;
		if (place == directory.root) return;
		place = directory.root;
		if (controller.text == directory.search) return;
		controller.text = directory.search;
		controller.selection = TextSelection.collapsed(offset: controller.text.length);
	}

	@override
	void dispose() {
		controller.dispose();
		uninitCallback();
		super.dispose();
	}

	void submit() {
		final logic.Entity directory = logic.current ?? logic.tabs.first;
		final String query = controller.text.trim();
		if (directory.search == query) return;
		directory.search = query;
		callback(tapah.SceneID.mainpage, tapah.EventType.view);
	}

	@override
	Widget build(BuildContext context) {
		return SizedBox(
			width: 240,
			height: 36,
			child: DecoratedBox(
				decoration: BoxDecoration(
					color: Colors.white,
					borderRadius: BorderRadius.circular(4),
					border: Border.all(color: Colors.grey[50]!,),
				),
				child: Padding(
					padding: const EdgeInsets.only(left: 10),
					child: Row(
						crossAxisAlignment: CrossAxisAlignment.center,
						children: [
							Expanded(
								child: Center(
									child: TextField(
										controller: controller,
										onChanged: (String text) => submit(),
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
											hintText: '搜索',
											hintStyle: TextStyle(
												fontSize: 13,
												height: 1,
												color: Color(0xFF8E8E93),
												leadingDistribution: TextLeadingDistribution.even,
											),
										),
									),
								),
							),
							widgets.MaterialButton(
								color: Colors.white,
								padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
								onTap: submit,
								child: const Icon(CupertinoIcons.search, size: 18, color: Colors.black),
							),
						],
					),
				),
			),
		);
	}
}
