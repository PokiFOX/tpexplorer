import 'package:flutter/material.dart';

import 'package:tpexplorer/logic/entity.dart';
import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/data.dart' as tapah;
import 'package:tpexplorer/tapah/function.dart' as tapah;
import 'package:tpexplorer/widgets/foldericon.dart' as widgets;

enum DirectoryType {
	folder,
	file,
	home,
	icloud,
	disk,
	trash,
	recent,
	share,
	airdrop,
	network,
	tag,
	allTags,
	group,
}

enum ViewMode {
	extralarge,
	large,
	medium,
	small,
	list,
	details,
	tiles,
	content,
}

enum ViewPane {
	none,
	details,
	preview,
}

enum ViewShow {
	navigation,
	compact,
	checkbox,
	fileextension,
	hidden,
}

enum SortField {
	name,
	modified,
	type,
	size,
	created,
	author,
	tag,
	title,
}

enum SortOrder {
	ascending,
	descending,
}

List<Entity> tabs = [Entity()];
List<Entity> sidebars = <Entity>[];
Entity? current;
ViewMode viewMode = ViewMode.details;
ViewPane viewPane = ViewPane.none;
List<bool> viewShow = List<bool>.filled(ViewShow.values.length, false)..[ViewShow.navigation.index] = true;
SortField sortField = SortField.name;
SortOrder sortOrder = SortOrder.ascending;
SortField? groupField;

Future<void> getLocations() async {
	if (await tapah.getLocations() == false) return;
	if (sidebars.isNotEmpty) return;
	final String home = tapah.getHomeDirectory();
	const List<String> fixed = <String>['Applications', 'Desktop', 'Documents', 'Downloads', 'Pictures', 'Music', 'Movies'];
	sidebars.add(Entity()..type = DirectoryType.recent..title = 'Recent'..root = ''..icon = const Icon(Icons.history, size: 18));
	sidebars.add(Entity()..type = DirectoryType.share..title = 'Share'..root = ''..icon = const Icon(Icons.share, size: 18));
	sidebars.add(Entity()..type = DirectoryType.group..title = 'Favorites'..root = ''..icon = null);
	sidebars.add(Entity()..type = DirectoryType.folder..title = 'Applications'..root = '/Applications'..icon = const Icon(Icons.apps, size: 18));
	sidebars.add(Entity()..type = DirectoryType.folder..title = 'Desktop'..root = '$home/Desktop'..icon = const Icon(Icons.computer, size: 18));
	sidebars.add(Entity()..type = DirectoryType.folder..title = 'Documents'..root = '$home/Documents'..icon = const Icon(Icons.insert_drive_file_outlined, size: 18));
	sidebars.add(Entity()..type = DirectoryType.folder..title = 'Downloads'..root = '$home/Downloads'..icon = const Icon(Icons.download_outlined, size: 18));
	sidebars.add(Entity()..type = DirectoryType.folder..title = 'Pictures'..root = '$home/Pictures'..icon = const Icon(Icons.photo_outlined, size: 18));
	sidebars.add(Entity()..type = DirectoryType.folder..title = 'Music'..root = '$home/Music'..icon = const Icon(Icons.music_note_outlined, size: 18));
	sidebars.add(Entity()..type = DirectoryType.folder..title = 'Movies'..root = '$home/Movies'..icon = const Icon(Icons.movie_outlined, size: 18));
	for (final tapah.SidebarEntry entry in tapah.favoriteFolders) {
		if (fixed.contains(entry.name)) continue;
		sidebars.add(Entity()..type = DirectoryType.folder..title = entry.name..root = entry.path ?? ''..icon = widgets.FolderIcon(path: entry.path ?? ''));
	}
	sidebars.add(Entity()..type = DirectoryType.group..title = 'Locations'..root = ''..icon = null);
	sidebars.add(Entity()..type = DirectoryType.disk..title = '/'..root = '/'..icon = const Icon(Icons.laptop_mac, size: 18));
	sidebars.add(Entity()..type = DirectoryType.icloud..title = 'iCloud Drive'..root = '$home/Library/Mobile Documents/com~apple~CloudDocs'..icon = const Icon(Icons.cloud_outlined, size: 18));
	sidebars.add(Entity()..type = DirectoryType.home..title = home.split('/').last..root = home..icon = const Icon(Icons.home_outlined, size: 18));
	for (final tapah.SidebarEntry entry in tapah.locations) {
		if (entry.path == '/') continue;
		sidebars.add(Entity()..type = DirectoryType.disk..title = entry.name..root = entry.path ?? ''..icon = const Icon(Icons.usb, size: 18));
	}
	sidebars.add(Entity()..type = DirectoryType.airdrop..title = 'AirDrop'..root = ''..icon = const Icon(Icons.wifi_tethering, size: 18));
	sidebars.add(Entity()..type = DirectoryType.network..title = 'Network'..root = ''..icon = const Icon(Icons.public, size: 18));
	sidebars.add(Entity()..type = DirectoryType.trash..title = 'Trash'..root = '$home/.Trash'..icon = const Icon(Icons.delete_outline, size: 18));
	sidebars.add(Entity()..type = DirectoryType.group..title = 'Tags'..root = ''..icon = null);
	for (final tapah.SidebarEntry entry in tapah.sidebarTags) {
		final Color? dot = switch (entry.color ?? 0) {
			1 => const Color(0xFF8E8E93),
			2 => const Color(0xFF34C759),
			3 => const Color(0xFFAF52DE),
			4 => const Color(0xFF007AFF),
			5 => const Color(0xFFFFCC00),
			6 => const Color(0xFFFF3B30),
			7 => const Color(0xFFFF9500),
			_ => null,
		};
		sidebars.add(Entity()..type = DirectoryType.tag..title = entry.name..root = ''..color = entry.color..icon = Container(
			width: 18,
			height: 18,
			alignment: Alignment.center,
			child: Container(
				width: 12,
				height: 12,
				decoration: BoxDecoration(
					color: dot,
					shape: BoxShape.circle,
					border: dot == null ? Border.all(color: const Color(0xFF8E8E93), width: 1.2) : null,
				),
			),
		));
	}
	sidebars.add(Entity()..type = DirectoryType.allTags..title = '所有标签...'..root = ''..icon = const Icon(Icons.power_settings_new, size: 16, color: Color(0xFF8E8E93)));
}
