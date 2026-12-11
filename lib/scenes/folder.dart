import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/data.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/tapah/function.dart' as tapah;
import 'package:tpexplorer/widgets/button.dart' as widgets;
import 'package:tpexplorer/widgets/foldericon.dart' as widgets;

class FolderWidget extends StatefulWidget {
	const FolderWidget({super.key});

	@override
	State<FolderWidget> createState() => FolderState();
}

class FolderState extends State<FolderWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		initCallback(tapah.SceneID.navigator);
		loadPlaces();
	}

	Future<void> loadPlaces() async {
		await tapah.getFavoriteFolders();
		await tapah.getLocations();
		if (!mounted) return;
		setState(() {});
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return ColoredBox(
			color: Colors.white,
			child: SizedBox(
			width: 250,
			child: ListView(
				padding: const EdgeInsets.symmetric(horizontal: 2),
				children: [
					const SizedBox(height: 10),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.history, size: 18,),
								const SizedBox(width: 8),
								Text('Recent', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.share, size: 18,),
								const SizedBox(width: 8),
								Text('Share', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					const SizedBox(height: 10,),
					Row(
						children: [
							const SizedBox(width: 10,),
							Text("Favorites", style: TextStyle(fontSize: 13, color: Colors.grey[400]),),
						],
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.apps, size: 18,),
								const SizedBox(width: 8),
								Text('Applications', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.computer, size: 18,),
								const SizedBox(width: 8),
								Text('Desktop', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.insert_drive_file_outlined, size: 18,),
								const SizedBox(width: 8),
								Text('Documents', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.download_outlined, size: 18,),
								const SizedBox(width: 8),
								Text('Downloads', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.photo_outlined, size: 18,),
								const SizedBox(width: 8),
								Text('Pictures', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.music_note_outlined, size: 18,),
								const SizedBox(width: 8),
								Text('Music', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.movie_outlined, size: 18,),
								const SizedBox(width: 8),
								Text('Movies', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					for (final tapah.SidebarEntry entry in tapah.favoriteFolders) if (<String>['Applications', 'Desktop', 'Documents', 'Downloads', 'Pictures', 'Music', 'Movies', '应用程序', '桌面', '文稿', '下载', '图片', '音乐', '影片'].contains(entry.name) == false) widgets.MaterialButton(
						padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								widgets.FolderIcon(path: entry.path ?? ''),
								const SizedBox(width: 8),
								Expanded(
									child: Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Colors.black)),
								),
							],
						),
					),
					const SizedBox(height: 10,),
					Row(
						children: [
							const SizedBox(width: 10,),
							Text("Locations", style: TextStyle(fontSize: 13, color: Colors.grey[400]),),
						],
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.cloud_outlined, size: 18,),
								const SizedBox(width: 8),
								Text('iCloud Drive', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.home_outlined, size: 18,),
								const SizedBox(width: 8),
								Text(tapah.getHomeDirectory().split('/').last, style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					for (final tapah.SidebarEntry entry in tapah.locations) widgets.MaterialButton(
						padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(entry.path == '/' ? Icons.laptop_mac : Icons.usb, size: 18,),
								const SizedBox(width: 8),
								Expanded(
									child: Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Colors.black)),
								),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.wifi_tethering, size: 18,),
								const SizedBox(width: 8),
								Text('AirDrop', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.public, size: 18,),
								const SizedBox(width: 8),
								Text('Network', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Icon(Icons.delete_outline, size: 18,),
								const SizedBox(width: 8),
								Text('Trash', style: TextStyle(fontSize: 13, color: Colors.black),),
							],
						),
					),
					const SizedBox(height: 10,),
					Row(
						children: [
							const SizedBox(width: 10,),
							Text("Tags", style: TextStyle(fontSize: 13, color: Colors.grey[400]),),
						],
					),
					for (final tapah.SidebarEntry entry in tapah.sidebarTags) widgets.MaterialButton(
						padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								Container(
									width: 18,
									height: 18,
									alignment: Alignment.center,
									child: Container(
										width: 12,
										height: 12,
										decoration: BoxDecoration(
											color: entry.color == null || entry.color == 0 ? null : tagColor(entry.color ?? 0),
											shape: BoxShape.circle,
											border: entry.color == null || entry.color == 0 ? Border.all(color: const Color(0xFF8E8E93), width: 1.2) : null,
										),
									),
								),
								const SizedBox(width: 8),
								Expanded(
									child: Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Colors.black)),
								),
							],
						),
					),
					widgets.MaterialButton(
						padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
						onTap: () {},
						child: Row(
							children: [
								SizedBox(
									width: 18,
									height: 18,
									child: Icon(Icons.power_settings_new, size: 16, color: Color(0xFF8E8E93)),
								),
								const SizedBox(width: 8),
								Text('所有标签...', style: TextStyle(fontSize: 13, color: Colors.black)),
							],
						),
					),
				],
			),
			),
		);
	}

	Color tagColor(int color) {
		switch (color) {
			case 1:
				return const Color(0xFF8E8E93);
			case 2:
				return const Color(0xFF34C759);
			case 3:
				return const Color(0xFFAF52DE);
			case 4:
				return const Color(0xFF007AFF);
			case 5:
				return const Color(0xFFFFCC00);
			case 6:
				return const Color(0xFFFF3B30);
			case 7:
				return const Color(0xFFFF9500);
			default:
				return const Color(0xFF8E8E93);
		}
	}
}

