import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/widgets/button.dart' as widgets;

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
		return Container(
			height: 50,
			color: Colors.white,
			child: Row(
				children: [
					const SizedBox(width: 10),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.add_circle_outline, size: 18),
								SizedBox(width: 4),
								Text('新建', style: TextStyle(fontSize: 13, color: Colors.black)),
								SizedBox(width: 4),
								Icon(Icons.keyboard_arrow_down, size: 12, color: Colors.grey),
							],
						),
					),
					const SizedBox(width: 10),
					VerticalDivider(width: 1, color: Colors.grey[400]!,),
					const SizedBox(width: 20),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(Icons.content_cut, size: 18, color: Colors.grey[600]!,),
					),
					const SizedBox(width: 8),
						widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(Icons.content_copy, size: 18, color: Colors.grey[600]!,),
					),
					const SizedBox(width: 8),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(Icons.content_paste, size: 18, color: Colors.grey[600]!,),
					),
					const SizedBox(width: 8),
										widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(Icons.drive_file_rename_outline, size: 18, color: Colors.grey[600]!,),
					),
					const SizedBox(width: 8),
										widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(Icons.share, size: 18, color: Colors.grey[600]!,),
					),
					const SizedBox(width: 8),
										widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(Icons.delete, size: 18, color: Colors.grey[600]!,),
					),
					const SizedBox(width: 20),
					VerticalDivider(width: 1, color: Colors.grey[400]!,),
					const SizedBox(width: 20),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Row(
							children: [
								Icon(CupertinoIcons.arrow_up_arrow_down, size: 18, color: Colors.grey[600]!),
								SizedBox(width: 4),
								Text('排序', style: TextStyle(fontSize: 13, color: Colors.black)),
								SizedBox(width: 4),
								Icon(Icons.keyboard_arrow_down, size: 12, color: Colors.grey),
							],
						),
					),
					const SizedBox(width: 10),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Row(
							children: [
								Icon(CupertinoIcons.bars, size: 18, color: Colors.grey[600]!),
								SizedBox(width: 4),
								Text('查看', style: TextStyle(fontSize: 13, color: Colors.black)),
								SizedBox(width: 4),
								Icon(Icons.keyboard_arrow_down, size: 12, color: Colors.grey),
							],
						),
					),
					const SizedBox(width: 20),
					VerticalDivider(width: 1, color: Colors.grey[400]!,),
					const SizedBox(width: 20),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Icon(CupertinoIcons.ellipsis, size: 18, color: Colors.grey[600]!,),
					),
					Expanded(child: Container()),
					widgets.MaterialButton(
						padding: EdgeInsets.all(8),
						onTap: () {},
						child: Row(
							children: [
								Icon(CupertinoIcons.sidebar_right, size: 18, color: Colors.grey[600]!),
								SizedBox(width: 4),
								Text('预览', style: TextStyle(fontSize: 13, color: Colors.black)),
							],
						),
					),
					const SizedBox(width: 10),
				],
			),
		);
	}
}
