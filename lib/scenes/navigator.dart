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
		return Container(
			height: 50,
			color: Color(0xFFF9F9F9),
			child: Padding(
				padding: EdgeInsets.symmetric(horizontal: 8),
				child: Row(
					children: [
						Icon(CupertinoIcons.arrow_left),
						SizedBox(width: 10),
						Icon(CupertinoIcons.arrow_right),
						SizedBox(width: 10),
						Icon(CupertinoIcons.arrow_up),
						SizedBox(width: 10),
						Icon(Icons.refresh),
						SizedBox(width: 10),
						Expanded(child: scenes.AddressWidget(),),
						SizedBox(width: 10),
						scenes.SearchWidget(),
					],
				),
			),
		);
	}
}
