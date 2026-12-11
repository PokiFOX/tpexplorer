import 'dart:async';
import 'dart:ffi';
import 'dart:io' show Platform;

import 'package:bonsoir/bonsoir.dart';
import 'package:disk_kit/disk_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:tpexplorer/logic/directory.dart' as logic;
import 'package:tpexplorer/tapah/class.dart';
import 'package:tpexplorer/tapah/const.dart';
import 'package:tpexplorer/tapah/data.dart';
import 'package:tpexplorer/widgets/foldericon.dart';

String readCString(Pointer<Char> pointer) {
	final List<int> codes = [];
	var index = 0;
	while (true) {
		final int byte = pointer[index];
		if (byte == 0) break;
		codes.add(byte);
		index += 1;
	}
	return String.fromCharCodes(codes);
}

String getHomeDirectory() {
	final DynamicLibrary lib = DynamicLibrary.open('/usr/lib/libSystem.B.dylib');
	final int Function() getuid = lib.lookupFunction<Uint32 Function(), int Function()>('getuid');
	final Pointer<Passwd> Function(int) getpwuid = lib.lookupFunction<Pointer<Passwd> Function(Uint32), Pointer<Passwd> Function(int)>('getpwuid');
	final Pointer<Passwd> passwd = getpwuid(getuid());
	if (passwd == nullptr) return Platform.environment['HOME'] ?? '';
	return readCString(passwd.ref.pwDir);
}

Future<Uint8List?> getFolderIcon(String path) {
	return folderIconTasks.putIfAbsent(path, () async {
		try {
			return await iconChannel.invokeMethod<Uint8List>('folder', path);
		} catch (error) {
			return null;
		}
	});
}

Future<void> getFavoriteFolders() async {
	if (favoriteFolders.isNotEmpty) return;
	try {
		final Object? raw = await sidebarChannel.invokeMethod<Object>('load');
		if (raw is! Map || favoriteFolders.isNotEmpty) return;
		for (final SidebarEntry entry in sidebarEntries(raw['favorites'])) {
			final String? path = entry.path;
			if (path == null) continue;
			favoriteFolders.add(entry);
		}
		sidebarTags.addAll(sidebarEntries(raw['tags']));
	} catch (error) {
		return;
	}
}

List<SidebarEntry> sidebarEntries(Object? raw) {
	if (raw is! List) return <SidebarEntry>[];
	final List<SidebarEntry> entries = <SidebarEntry>[];
	for (final Object? entry in raw) {
		if (entry is! Map) continue;
		final Object? name = entry['name'];
		if (name is! String || name.isEmpty) continue;
		final Object? path = entry['path'];
		final Object? color = entry['color'];
		entries.add(SidebarEntry(
			name: name,
			path: path is String && path.isNotEmpty ? path : null,
			color: color is int ? color : null,
		));
	}
	return entries;
}

Future<void> getLocations() async {
	if (locations.isNotEmpty) return;
	try {
		final List<DiskInfo> disks = await const DiskKit().getDisks();
		final Set<String> seen = <String>{};
		final List<SidebarEntry> internal = <SidebarEntry>[];
		final List<SidebarEntry> external = <SidebarEntry>[];
		const List<String> hidden = <String>['Preboot', 'Recovery', 'VM', 'Update', 'xART', 'xarts', 'Hardware', 'iSCPreboot'];
		for (final DiskInfo disk in disks) {
			final String? path = disk.volumePath;
			if (path == null || path.isEmpty || !seen.add(path)) continue;
			final String? volumeName = disk.volumeName;
			final String name = (volumeName != null && volumeName.isNotEmpty) ? volumeName : (disk.name ?? path);
			if (hidden.contains(name) || name.endsWith(' - Data')) continue;
			if (path.startsWith('/System') || path.startsWith('/Library') || path.startsWith('/private') || path.contains('tmp-mount-')) continue;
			if (path != '/' && path.startsWith('/Volumes/') == false) continue;
			final SidebarEntry entry = SidebarEntry(name: name, path: path);
			if (disk.isInternal == true || path == '/') {
				internal.add(entry);
			} else {
				external.add(entry);
			}
		}
		if (locations.isEmpty) {
			locations.addAll(external);
			locations.addAll(internal);
		}
	} catch (error) {
		return;
	}
	if (logic.sidebars.isNotEmpty) return;
	final String home = getHomeDirectory();
	const List<String> fixed = <String>['Applications', 'Desktop', 'Documents', 'Downloads', 'Pictures', 'Music', 'Movies'];
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.recent..title = 'Recent'..root = ''..icon = const Icon(Icons.history, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.share..title = 'Share'..root = ''..icon = const Icon(Icons.share, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.group..title = 'Favorites'..root = ''..icon = null);
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.folder..title = 'Applications'..root = '/Applications'..icon = const Icon(Icons.apps, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.folder..title = 'Desktop'..root = '$home/Desktop'..icon = const Icon(Icons.computer, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.folder..title = 'Documents'..root = '$home/Documents'..icon = const Icon(Icons.insert_drive_file_outlined, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.folder..title = 'Downloads'..root = '$home/Downloads'..icon = const Icon(Icons.download_outlined, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.folder..title = 'Pictures'..root = '$home/Pictures'..icon = const Icon(Icons.photo_outlined, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.folder..title = 'Music'..root = '$home/Music'..icon = const Icon(Icons.music_note_outlined, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.folder..title = 'Movies'..root = '$home/Movies'..icon = const Icon(Icons.movie_outlined, size: 18));
	for (final SidebarEntry entry in favoriteFolders) {
		if (fixed.contains(entry.name)) continue;
		logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.folder..title = entry.name..root = entry.path ?? ''..icon = FolderIcon(path: entry.path ?? ''));
	}
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.group..title = 'Locations'..root = ''..icon = null);
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.icloud..title = 'iCloud Drive'..root = '$home/Library/Mobile Documents/com~apple~CloudDocs'..icon = const Icon(Icons.cloud_outlined, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.home..title = home.split('/').last..root = home..icon = const Icon(Icons.home_outlined, size: 18));
	for (final SidebarEntry entry in locations) {
		logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.disk..title = entry.name..root = entry.path ?? ''..icon = Icon(entry.path == '/' ? Icons.laptop_mac : Icons.usb, size: 18));
	}
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.airdrop..title = 'AirDrop'..root = ''..icon = const Icon(Icons.wifi_tethering, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.network..title = 'Network'..root = ''..icon = const Icon(Icons.public, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.trash..title = 'Trash'..root = '$home/.Trash'..icon = const Icon(Icons.delete_outline, size: 18));
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.group..title = 'Tags'..root = ''..icon = null);
	for (final SidebarEntry entry in sidebarTags) {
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
		logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.tag..title = entry.name..root = ''..color = entry.color..icon = Container(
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
	logic.sidebars.add(logic.Directory()..type = logic.DirectoryType.allTags..title = '所有标签...'..root = ''..icon = const Icon(Icons.power_settings_new, size: 16, color: Color(0xFF8E8E93)));
}

Future<void> getComputers() async {
	if (computers.isNotEmpty) return;
	final BonsoirDiscovery discovery = BonsoirDiscovery(type: '_smb._tcp', printLogs: false);
	StreamSubscription<BonsoirDiscoveryEvent>? subscription;
	try {
		await discovery.initialize();
		final Set<String> names = <String>{};
		subscription = discovery.eventStream?.listen((BonsoirDiscoveryEvent event) {
			if (event is BonsoirDiscoveryServiceFoundEvent) {
				final String name = event.service.name;
				if (name.isNotEmpty) names.add(name);
			}
		});
		await discovery.start();
		await Future<void>.delayed(const Duration(seconds: 2));
		await subscription?.cancel();
		subscription = null;
		await discovery.stop();
		if (computers.isNotEmpty) return;
		computers.addAll(names);
	} catch (error) {
		await subscription?.cancel();
		try {
			await discovery.stop();
		} catch (stopError) {
			return;
		}
	}
}
