import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/logic.dart' as logic;
import 'package:tpexplorer/logic/entity.dart' as logic;

class AddressWidget extends StatefulWidget {
	const AddressWidget({super.key});

	@override
	State<AddressWidget> createState() => AddressState();
}

class AddressState extends State<AddressWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.address);
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		final logic.Entity? directory = logic.current ?? (logic.tabs.isEmpty ? null : logic.tabs.first);
		final String text = directory == null ? '' : (directory.title.isNotEmpty ? directory.title : directory.root);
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
							child: SingleChildScrollView(
								scrollDirection: Axis.horizontal,
								child: Text(text, style: const TextStyle(fontSize: 13, color: Colors.black)),
							),
						),
					],
				),
			),
		);
	}
}
