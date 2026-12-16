import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:math';
import 'package:flutter/services.dart';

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

String messageId() {
	final Random random = Random();
	final List<int> bytes = List<int>.generate(16, (int index) => random.nextInt(256));
	bytes[6] = (bytes[6] & 0x0f) | 0x40;
	bytes[8] = (bytes[8] & 0x3f) | 0x80;
	final String hex = bytes.map((int byte) => byte.toRadixString(16).padLeft(2, '0')).join();
	return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

Future<void> getComputers() async {
	if (computers.isNotEmpty) return;
	final Set<String> names = <String>{};
	final List<RawDatagramSocket> sockets = <RawDatagramSocket>[];
	final HttpClient client = HttpClient();
	try {
		final List<InternetAddress> locals = <InternetAddress>[];
		for (final NetworkInterface interface in await NetworkInterface.list()) {
			for (final InternetAddress address in interface.addresses) {
				if (address.type != InternetAddressType.IPv4 || address.isLoopback) continue;
				if (address.address.startsWith('169.254.')) continue;
				locals.add(address);
			}
		}
		final Map<String, String> hosts = <String, String>{};
		final RegExp endpoint = RegExp(r'Address>(urn:uuid:[^<]+)<');
		final RegExp address = RegExp(r'XAddrs>([^<]+)<');
		for (final InternetAddress local in locals) {
			final RawDatagramSocket socket = await RawDatagramSocket.bind(local, 0);
			sockets.add(socket);
			socket.readEventsEnabled = true;
			socket.listen((RawSocketEvent event) {
				if (event != RawSocketEvent.read) return;
				Datagram? datagram = socket.receive();
				while (datagram != null) {
					final String text = utf8.decode(datagram.data, allowMalformed: true);
					final RegExpMatch? target = endpoint.firstMatch(text);
					final RegExpMatch? place = address.firstMatch(text);
					if (target != null && place != null) hosts[target.group(1)!] = place.group(1)!.split(' ').first;
					datagram = socket.receive();
				}
			});
		}
		await Future<void>.delayed(const Duration(milliseconds: 50));
		final InternetAddress group = InternetAddress('239.255.255.250');
		for (int turn = 0; turn < 3; turn++) {
			final String probe = '<?xml version="1.0" encoding="utf-8"?>'
				'<soap:Envelope xmlns:soap="http://www.w3.org/2003/05/soap-envelope" xmlns:wsa="http://schemas.xmlsoap.org/ws/2004/08/addressing" xmlns:wsd="http://schemas.xmlsoap.org/ws/2005/04/discovery">'
				'<soap:Header><wsa:Action>http://schemas.xmlsoap.org/ws/2005/04/discovery/Probe</wsa:Action>'
				'<wsa:MessageID>urn:uuid:${messageId()}</wsa:MessageID>'
				'<wsa:To>urn:schemas-xmlsoap-org:ws:2005:04:discovery</wsa:To></soap:Header>'
				'<soap:Body><wsd:Probe><wsd:Types xmlns:pub="http://schemas.microsoft.com/windows/pub/2005/07">pub:Computer</wsd:Types></wsd:Probe></soap:Body>'
				'</soap:Envelope>';
			final List<int> packet = utf8.encode(probe);
			for (final RawDatagramSocket socket in sockets) {
				socket.send(packet, group, 3702);
			}
			await Future<void>.delayed(const Duration(seconds: 1));
		}
		final RegExp computer = RegExp(r'Computer>([^<]+)<');
		await Future.wait(hosts.entries.map((MapEntry<String, String> host) async {
			try {
				final HttpClientRequest request = await client.postUrl(Uri.parse(host.value)).timeout(const Duration(seconds: 2));
				request.headers.set(HttpHeaders.contentTypeHeader, 'application/soap+xml; charset=utf-8');
				request.add(utf8.encode(
					'<?xml version="1.0" encoding="utf-8"?>'
					'<s:Envelope xmlns:s="http://www.w3.org/2003/05/soap-envelope" xmlns:a="http://schemas.xmlsoap.org/ws/2004/08/addressing">'
					'<s:Header><a:Action s:mustUnderstand="1">http://schemas.xmlsoap.org/ws/2004/09/transfer/Get</a:Action>'
					'<a:MessageID>urn:uuid:${messageId()}</a:MessageID>'
					'<a:To s:mustUnderstand="1">${host.key}</a:To>'
					'<a:ReplyTo><a:Address>http://schemas.xmlsoap.org/ws/2004/08/addressing/role/anonymous</a:Address></a:ReplyTo>'
					'</s:Header><s:Body/></s:Envelope>',
				));
				final HttpClientResponse response = await request.close().timeout(const Duration(seconds: 2));
				final String body = await response.transform(utf8.decoder).join();
				if (response.statusCode != 200) return;
				final RegExpMatch? matched = computer.firstMatch(body);
				if (matched == null) return;
				final String name = matched.group(1)!.split('/').first.trim();
				if (name.isNotEmpty) names.add(name);
			} catch (error) {
				return;
			}
		}));
		if (computers.isNotEmpty) return;
		computers.addAll(names);
	} catch (error) {
		return;
	} finally {
		client.close(force: true);
		for (final RawDatagramSocket socket in sockets) {
			socket.close();
		}
	}
}

Future<void> getRecents() async {
	if (recents.isNotEmpty) return;
	try {
		final ProcessResult result = await Process.run('mdfind', <String>['-attr', 'kMDItemLastUsedDate', 'kMDItemLastUsedDate >= \$time.today(-7)']);
		if (result.exitCode != 0 || result.stdout is! String) return;
		final List<({String path, DateTime used})> found = <({String path, DateTime used})>[];
		for (final String line in (result.stdout as String).split('\n')) {
			const String mark = '   kMDItemLastUsedDate = ';
			final int index = line.indexOf(mark);
			if (index <= 0) continue;
			final String path = line.substring(0, index);
			String raw = line.substring(index + mark.length).trim().replaceFirst(' ', 'T');
			final int zone = raw.lastIndexOf(' ');
			if (zone > 0) raw = raw.replaceRange(zone, zone + 1, '');
			if (RegExp(r'[+-]\d{4}$').hasMatch(raw)) raw = '${raw.substring(0, raw.length - 2)}:${raw.substring(raw.length - 2)}';
			final DateTime? used = DateTime.tryParse(raw);
			if (path.isEmpty || used == null) continue;
			found.add((path: path, used: used));
		}
		found.sort((({String path, DateTime used}) a, ({String path, DateTime used}) b) => b.used.compareTo(a.used));
		for (final ({String path, DateTime used}) item in found) {
			recents.add(item.path);
		}
	} catch (error) {
		return;
	}
}

Future<void> getTagged(String name) async {
	if (name.isEmpty || tagged.containsKey(name)) return;
	try {
		final String escaped = name.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
		final ProcessResult result = await Process.run('mdfind', <String>['kMDItemUserTags == "$escaped*"c']);
		if (result.exitCode != 0 || result.stdout is! String) return;
		final List<String> paths = <String>[];
		for (final String line in (result.stdout as String).split('\n')) {
			final String path = line.trim();
			if (path.isEmpty) continue;
			paths.add(path);
		}
		tagged[name] = paths;
	} catch (error) {
		return;
	}
}
