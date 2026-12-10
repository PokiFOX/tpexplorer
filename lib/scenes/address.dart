import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/directory.dart' as logic;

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
						Icon(CupertinoIcons.device_laptop, size: 18),
						SizedBox(width: 6),
						Text(logic.current?.root ?? '', style: TextStyle(fontSize: 13, color: Colors.black),),
					],
				),
			),
		);
	}
}
