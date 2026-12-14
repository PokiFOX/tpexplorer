import 'package:flutter/material.dart';

import 'package:tpexplorer/logic/directory.dart' as logic;

class FileIconWidget extends StatelessWidget {
	const FileIconWidget({super.key, required this.size});

	final logic.ViewMode size;

	@override
	Widget build(BuildContext context) {
		return const SizedBox.expand();
	}
}
