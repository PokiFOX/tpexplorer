import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/directory.dart' as logic;
import 'package:tpexplorer/widgets/button.dart' as widgets;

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
		final logic.Directory? directory = logic.current ?? (logic.tabs.isEmpty ? null : logic.tabs.first);
		final List<String> parts = directory == null ? <String>[] : directory.segments();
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
						const Icon(CupertinoIcons.device_laptop, size: 18),
						const SizedBox(width: 6),
						Expanded(
							child: SingleChildScrollView(
								scrollDirection: Axis.horizontal,
								child: Row(
									children: [
										for (var index = 0; index < parts.length; index++) ...[
											if (index > 0) const Icon(Icons.chevron_right, size: 14, color: Colors.grey),
											widgets.MaterialButton(
												color: Colors.white,
												padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
												borderRadius: 4,
												onTap: () {},
												child: Text(parts[index], style: const TextStyle(fontSize: 13, color: Colors.black)),
											),
										],
									],
								),
							),
						),
					],
				),
			),
		);
	}
}
