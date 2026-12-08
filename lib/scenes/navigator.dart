import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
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
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return const ColoredBox(
			color: Color(0xFFF9F9F9),
			child: SizedBox(
				height: 46,
				child: Padding(
					padding: EdgeInsets.symmetric(horizontal: 8),
					child: Row(
						children: [
							Icon(CupertinoIcons.arrow_left),
							Icon(CupertinoIcons.arrow_right),
							Icon(CupertinoIcons.arrow_up),
							Icon(Icons.refresh),
							SizedBox(width: 6),
							Expanded(child: scenes.AddressWidget(),),
							SizedBox(width: 8),
							scenes.SearchWidget(),
						],
					),
				),
			),
		);
	}
}
