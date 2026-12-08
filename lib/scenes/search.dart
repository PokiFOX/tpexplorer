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
			height: 32,
			child: DecoratedBox(
				decoration: BoxDecoration(
					color: Colors.white,
					borderRadius: BorderRadius.circular(4),
					border: Border.all(color: Colors.grey),
				),
				child: Padding(
					padding: const EdgeInsets.symmetric(horizontal: 10),
				),
			),
		);
	}
}
