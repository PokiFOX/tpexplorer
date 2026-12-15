import 'dart:io' as io;

import 'package:flutter/material.dart';

import 'package:tpexplorer/logic/logic.dart';
import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/tapah/function.dart' as tapah;
import 'package:tpexplorer/widgets/foldericon.dart';

class Entity {
	Entity() {
		root = tapah.getHomeDirectory();
		icon = const Icon(Icons.home_outlined, size: 18);
	}
	String root = '';
	String title = '';
	Widget? icon;
	int created = 0;
	int modified = 0;
	int size = 0;
	String author = '';
	String tag = '';
	String kind = '';
	String docTitle = '';
	DirectoryType type = DirectoryType.home;
	int? color;
	List<Entity> entities = <Entity>[];
	bool read = false;
	Entity? parent;
	Entity? place;
	Entity? top;
	List<Entity> history = <Entity>[];
	int historyIndex = -1;
	String search = '';

	Future<void> load() async {
		if (read) return;
		if (root.isEmpty) {
			read = true;
			return;
		}
		final String loading = root;
		final List<Entity> listed = <Entity>[];
		try {
			await for (final io.FileSystemEntity entity in io.Directory(root).list(followLinks: false)) {
				final String path = entity.path;
				final String name = path.split('/').last;
				final bool app = name.toLowerCase().endsWith('.app');
				final Entity child = Entity();
				child.type = entity is io.Directory && app == false ? DirectoryType.folder : DirectoryType.file;
				child.icon = null;
				child.parent = this;
				child.root = path;
				child.title = name;
				listed.add(child);
			}
		} catch (error) {
			return;
		}
		if (root != loading) return;
		final List<Object?> raw = await tapah.getFileInfos(listed.map((Entity entity) => entity.root).toList());
		if (root != loading) return;
		final Map<String, Map> infos = <String, Map>{};
		for (final Object? entry in raw) {
			if (entry is! Map) continue;
			final Object? path = entry['path'];
			if (path is! String || path.isEmpty) continue;
			infos[path] = entry;
		}
		for (final Entity child in listed) {
			final Map? loaded = infos[child.root];
			final Object? created = loaded?['created'];
			final Object? author = loaded?['author'];
			final Object? tag = loaded?['tag'];
			final Object? title = loaded?['title'];
			final Object? kind = loaded?['kind'];
			child.created = created is int ? created : created is double ? created.toInt() : 0;
			child.author = author is String ? author : '';
			child.tag = tag is String ? tag : '';
			child.docTitle = title is String ? title : '';
			child.kind = kind is String ? kind : '';
			try {
				final io.FileStat stat = io.FileStat.statSync(child.root);
				child.modified = stat.modified.millisecondsSinceEpoch;
				child.size = stat.size;
			} catch (error) {
				child.modified = 0;
				child.size = 0;
			}
		}
		entities = listed;
		read = true;
	}

	bool get canBack => historyIndex > 0;

	bool get canForward => historyIndex >= 0 && historyIndex < history.length - 1;

	bool get canUp {
		if (place == null || place!.parent == null) return false;
		if (top != null && (place == top || place!.root == top!.root)) return false;
		return true;
	}

	void back() {
		if (canBack == false) return;
		historyIndex -= 1;
		open(history[historyIndex], record: false);
	}

	void forward() {
		if (canForward == false) return;
		historyIndex += 1;
		open(history[historyIndex], record: false);
	}

	void up() {
		if (canUp == false || place?.parent == null) return;
		open(place!.parent!);
	}

	void open(Entity child, {bool sidebar = false, bool record = true}) {
		if (child.parent == this && place == null) {
			final Entity holder = Entity();
			holder.type = type;
			holder.title = title;
			holder.root = root;
			holder.icon = icon;
			holder.color = color;
			holder.entities = entities;
			holder.read = read;
			for (final Entity item in holder.entities) {
				item.parent = holder;
			}
			place = holder;
			top ??= holder;
		}
		if (sidebar) top = child;
		if (root != child.root) search = '';
		if (record) {
			if (historyIndex < history.length - 1) history.removeRange(historyIndex + 1, history.length);
			if (place != null && (history.isEmpty || history.last != place)) history.add(place!);
			if (history.isEmpty || history.last != child) history.add(child);
			historyIndex = history.length - 1;
		}
		place = child;
		type = child.type;
		title = child.title;
		root = child.root;
		color = child.color;
		icon = child.icon ?? (child.root.isEmpty ? null : FolderIcon(path: child.root, size: 18));
		current = this;
		child.load().then((_) {
			if (place != child) return;
			entities = child.entities;
			read = child.read;
			tapah.EventManager().call(tapah.SceneID.mainpage, tapah.EventType.selectfolder);
		});
	}

	List<String> pathlist() {
		final List<String> list = root.split('/');
		if (list.isEmpty) return [];
		if (list.length == 1) return ['/'];
		return list.sublist(1);
	}

	List<String> segments() {
		if (title.isNotEmpty) return <String>[title];
		return pathlist().where((String part) => part.isNotEmpty).toList();
	}
}
