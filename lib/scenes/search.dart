import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;

class SearchWidget extends StatefulWidget {
	const SearchWidget({super.key});

	@override
	State<SearchWidget> createState() => SearchState();
}

class SearchState extends State<SearchWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.search);
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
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
					padding: const EdgeInsets.symmetric(horizontal: 10),
					child: Row(
						crossAxisAlignment: CrossAxisAlignment.center,
						children: [
							const Icon(CupertinoIcons.search, size: 18),
							const SizedBox(width: 6),
							Expanded(
								child: Center(
									child: TextField(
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
							),
						],
					),
				),
			),
		);
	}
}
