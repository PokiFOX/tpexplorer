import 'dart:async';
import 'dart:ffi';
import 'dart:io' show Platform;
import 'package:flutter/services.dart';

import 'package:bonsoir/bonsoir.dart';
import 'package:disk_kit/disk_kit.dart';

import 'package:tpexplorer/tapah/class.dart';
import 'package:tpexplorer/tapah/const.dart';
import 'package:tpexplorer/tapah/data.dart';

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

String dateText(int value) {
	if (value <= 0) return '';
	final DateTime time = DateTime.fromMillisecondsSinceEpoch(value);
	final String month = time.month.toString().padLeft(2, '0');
	final String day = time.day.toString().padLeft(2, '0');
	final String hour = time.hour.toString().padLeft(2, '0');
	final String minute = time.minute.toString().padLeft(2, '0');
	return '${time.year}/$month/$day $hour:$minute';
}

String sizeText(int size) {
	if (size < 1024) return '$size B';
	if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(0)} KB';
	if (size < 1024 * 1024 * 1024) return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
	return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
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

Future<List<Object?>> getFileInfos(List<String> paths) async {
	if (paths.isEmpty) return <Object?>[];
	try {
		final Object? raw = await iconChannel.invokeMethod<Object>('info', paths);
		if (raw is! List) return <Object?>[];
		return List<Object?>.from(raw);
	} catch (error) {
		return <Object?>[];
	}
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

Future<bool> getLocations() async {
	if (locations.isNotEmpty) return true;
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
		return true;
	} catch (error) {
		return false;
	}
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
