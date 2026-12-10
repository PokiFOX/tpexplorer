import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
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
			color: Colors.grey[100],
			child: Padding(
				padding: EdgeInsets.symmetric(horizontal: 8),
				child: Row(
					children: [
						SizedBox(width: 10),
						widgets.MaterialButton(
							color: Colors.grey[100],
							padding: EdgeInsets.all(8),
							onTap: () {},
							child: Icon(CupertinoIcons.arrow_left, size: 18,),
						),
						SizedBox(width: 8),
						widgets.MaterialButton(
							color: Colors.grey[100],
							padding: EdgeInsets.all(8),
							onTap: () {},
							child: Icon(CupertinoIcons.arrow_right, size: 18),
						),
						SizedBox(width: 8),
						widgets.MaterialButton(
							color: Colors.grey[100],
							padding: EdgeInsets.all(8),
							onTap: () {},
							child: Icon(CupertinoIcons.arrow_up, size: 18),
						),
						SizedBox(width: 8),
						widgets.MaterialButton(
							color: Colors.grey[100],
							padding: EdgeInsets.all(8),
							onTap: () {},
							child: Icon(Icons.refresh, size: 18),
						),
						SizedBox(width: 20),
						Expanded(child: scenes.AddressWidget(),),
						SizedBox(width: 20),
						scenes.SearchWidget(),
						SizedBox(width: 10),
					],
				),
			),
		);
	}
}
