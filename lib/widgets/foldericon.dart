import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:tpexplorer/tapah/function.dart' as tapah;

class FolderIcon extends StatelessWidget {
	const FolderIcon({super.key, required this.path, this.size = 16});

	final String path;
	final double size;

	@override
	Widget build(BuildContext context) {
		return FutureBuilder<Uint8List?>(
			future: tapah.getFolderIcon(path),
			builder: (BuildContext context, AsyncSnapshot<Uint8List?> snapshot) {
				final Uint8List? bytes = snapshot.data;
				if (bytes == null) {
					return Icon(Icons.folder, size: size, color: Colors.grey[600]);
				}
				return Image.memory(bytes, width: size, height: size, gaplessPlayback: true, filterQuality: FilterQuality.medium);
			},
		);
	}
}
