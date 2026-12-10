import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

MethodChannel iconChannel = MethodChannel('tpexplorer/icon');
final Map<String, Future<Uint8List?>> folderIconTasks = {};

Future<Uint8List?> folderIcon(String path) {
	return folderIconTasks.putIfAbsent(path, () async {
		try {
			return await iconChannel.invokeMethod<Uint8List>('folder', path);
		} catch (error) {
			return null;
		}
	});
}

class FolderIcon extends StatelessWidget {
	const FolderIcon({super.key, required this.path});

	final String path;


	@override
	Widget build(BuildContext context) {
		return FutureBuilder<Uint8List?>(
			future: folderIcon(path),
			builder: (BuildContext context, AsyncSnapshot<Uint8List?> snapshot) {
				final Uint8List? bytes = snapshot.data;
				if (bytes == null) {
					return Icon(Icons.folder, size: 16, color: Colors.grey[600]);
				}
				return Image.memory(bytes, width: 16, height: 16, gaplessPlayback: true);
			},
		);
	}
}
