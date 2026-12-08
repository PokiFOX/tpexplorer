import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;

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
		return const DecoratedBox(
			decoration: BoxDecoration(
				color: Color(0xFFFCFCFC),
				border: Border(
					top: BorderSide(color: Color(0xFFE5E5E5)),
					bottom: BorderSide(color: Color(0xFFE5E5E5)),
				),
			),
			child: SizedBox(height: 40, width: double.infinity),
		);
	}
}
