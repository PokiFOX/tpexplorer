import 'dart:async';
import 'dart:io' as io;
import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/data.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/tapah/function.dart' as tapah;
import 'package:tpexplorer/logic/logic.dart';
import 'package:tpexplorer/widgets/foldericon.dart' as widgets;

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
	Set<String> picked = <String>{};
	String? pickAnchor;
	Future<void>? reading;

	void pick(List<Entity> visible, Entity entity, {required bool command, required bool shift}) {
		if (command && shift == false) {
			if (picked.contains(entity.root)) {
				picked.remove(entity.root);
			} else {
				picked.add(entity.root);
			}
			pickAnchor = entity.root;
			tapah.EventManager().call(tapah.SceneID.mainpage, tapah.EventType.clip);
			return;
		}
		if (shift && pickAnchor != null) {
			final int start = visible.indexWhere((Entity item) => item.root == pickAnchor);
			final int end = visible.indexWhere((Entity item) => item.root == entity.root);
			if (start >= 0 && end >= 0) {
				final int from = start < end ? start : end;
				final int to = start < end ? end : start;
				picked.clear();
				for (int index = from; index <= to; index++) {
					picked.add(visible[index].root);
				}
				tapah.EventManager().call(tapah.SceneID.mainpage, tapah.EventType.clip);
				return;
			}
		}
		picked
			..clear()
			..add(entity.root);
		pickAnchor = entity.root;
		tapah.EventManager().call(tapah.SceneID.mainpage, tapah.EventType.clip);
	}

	void clearPick() {
		picked.clear();
		pickAnchor = null;
		tapah.EventManager().call(tapah.SceneID.mainpage, tapah.EventType.clip);
	}

	void trimPick(List<Entity> visible) {
		final int before = picked.length;
		final String? anchor = pickAnchor;
		final Set<String> roots = <String>{};
		for (final Entity entity in visible) {
			roots.add(entity.root);
		}
		picked.removeWhere((String path) => roots.contains(path) == false);
		if (pickAnchor != null && roots.contains(pickAnchor) == false) pickAnchor = null;
		if (picked.length == before && pickAnchor == anchor) return;
		tapah.EventManager().call(tapah.SceneID.mainpage, tapah.EventType.clip);
	}

	Future<void> load() async {
		final bool again = root.isEmpty && (type == DirectoryType.network || type == DirectoryType.recent);
		if (read && again == false) return;
		if (reading != null) {
			await reading;
			return;
		}
		final Completer<void> done = Completer<void>();
		reading = done.future;
		try {
			await readFolder();
		} finally {
			reading = null;
			if (done.isCompleted == false) done.complete();
		}
	}

	Future<void> readFolder() async {
		if (type == DirectoryType.network && root.isEmpty) {
			await tapah.getComputers();
			final List<Entity> listed = <Entity>[];
			for (final String name in tapah.computers) {
				final Entity child = Entity();
				child.type = DirectoryType.network;
				child.icon = const Icon(Icons.computer, size: 16);
				child.parent = this;
				child.root = 'smb://$name';
				child.title = name;
				listed.add(child);
			}
			entities = listed;
			read = true;
			keep();
			return;
		}
		if ((type == DirectoryType.recent || type == DirectoryType.tag) && root.isEmpty) {
			final List<String> paths;
			if (type == DirectoryType.recent) {
				await tapah.getRecents();
				paths = tapah.recents;
			} else {
				await tapah.getTagged(title);
				paths = tapah.tagged[title] ?? <String>[];
			}
			final List<Entity> listed = <Entity>[];
			for (final String path in paths) {
				final String name = path.split('/').last;
				if (name.isEmpty) continue;
				io.FileSystemEntityType kind = io.FileSystemEntityType.notFound;
				try {
					kind = io.FileSystemEntity.typeSync(path);
				} catch (error) {
					continue;
				}
				if (kind == io.FileSystemEntityType.notFound) continue;
				final bool app = name.toLowerCase().endsWith('.app');
				final Entity child = Entity();
				child.type = kind == io.FileSystemEntityType.directory && app == false ? DirectoryType.folder : DirectoryType.file;
				child.icon = null;
				child.parent = this;
				child.root = path;
				child.title = name;
				listed.add(child);
			}
			await fillInfos(listed);
			entities = listed;
			read = true;
			keep();
			return;
		}
		if (root.isEmpty || root.startsWith('smb://')) {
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
		await fillInfos(listed);
		if (root != loading) return;
		entities = listed;
		read = true;
		keep();
	}

	Future<void> fillInfos(List<Entity> listed) async {
		final List<Object?> raw = await tapah.getFileInfos(listed.map((Entity entity) => entity.root).toList());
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
			final Object? display = loaded?['display'];
			child.created = created is int ? created : created is double ? created.toInt() : 0;
			child.author = author is String ? author : '';
			child.tag = tag is String ? tag : '';
			child.docTitle = title is String ? title : '';
			child.kind = kind is String ? kind : '';
			if (child.title.toLowerCase().endsWith('.app') && display is String && display.isNotEmpty) child.title = display;
			try {
				final io.FileStat stat = io.FileStat.statSync(child.root);
				child.modified = stat.modified.millisecondsSinceEpoch;
				child.size = stat.size;
			} catch (error) {
				child.modified = 0;
				child.size = 0;
			}
		}
	}

	void keep() {
		if (history.isNotEmpty || tabs.contains(this) == false) return;
		final Entity here = Entity();
		here.type = type;
		here.title = title;
		here.root = root;
		here.icon = icon;
		here.color = color;
		here.entities = entities;
		here.read = read;
		for (final Entity item in here.entities) {
			item.parent = here;
		}
		history.add(here);
		historyIndex = 0;
		place = here;
		top ??= here;
	}

	bool get canBack => historyIndex > 0;

	bool get canForward => historyIndex >= 0 && historyIndex < history.length - 1;

	String above() {
		if (root.isEmpty || root == '/') return '';
		final int slash = root.lastIndexOf('/');
		if (slash <= 0) return '/';
		return root.substring(0, slash);
	}

	bool get canUp {
		if (place == null || place!.above().isEmpty) return false;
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

	Entity? get upPlace {
		if (canUp == false || place == null) return null;
		final String parent = place!.above();
		Entity? target = place!.parent;
		if (target == null || target == this || target.root != parent) target = null;
		if (target == null && top != null && top!.root == parent) target = top;
		if (target == null) {
			for (final Entity entry in history) {
				if (entry.root != parent) continue;
				target = entry;
				break;
			}
		}
		return target;
	}

	void up() {
		final Entity? target = upPlace;
		if (target == null) return;
		open(target);
	}

	void refresh() {
		final Entity node = place ?? this;
		final String loading = node.root;
		node.read = false;
		node.load().then((_) {
			if (node.read == false || root != loading) return;
			if (place != null && place != node) return;
			entities = node.entities;
			read = node.read;
			tapah.EventManager().call(tapah.SceneID.mainpage, tapah.EventType.selectfolder);
		});
	}

	void open(Entity child, {bool sidebar = false, bool record = true}) {
		keep();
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
		icon = child.icon ?? (child.root.isEmpty ? null : widgets.FolderIcon(path: child.root, size: 18));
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

	List<Entity> segments([String? path]) {
		String target = (path ?? root).trim();
		while (target.length > 1 && target.endsWith('/')) {
			target = target.substring(0, target.length - 1);
		}
		if (target.isEmpty) {
			if (title.isEmpty) return <Entity>[];
			return <Entity>[this];
		}
		Entity? anchor = top;
		bool rooted = anchor != null && anchor.root.isNotEmpty && (anchor.root == '/' ? target.startsWith('/') : (target == anchor.root || target.startsWith('${anchor.root}/')));
		if (rooted == false) {
			anchor = null;
			for (final Entity entry in sidebars) {
				if (entry.type != type || entry.root.isEmpty || entry.root != target) continue;
				anchor = entry;
				rooted = true;
				break;
			}
		}
		final List<String> paths = <String>[];
		if (rooted) {
			paths.add(anchor!.root);
			if (target != anchor.root) {
				final String rest = anchor.root == '/' ? target.substring(1) : target.substring(anchor.root.length + 1);
				String prefix = anchor.root == '/' ? '' : anchor.root;
				for (final String part in rest.split('/')) {
					if (part.isEmpty) continue;
					prefix = prefix.isEmpty ? '/$part' : '$prefix/$part';
					paths.add(prefix);
				}
			}
		} else {
			paths.add('/');
			if (target != '/') {
				final String body = target.startsWith('/') ? target.substring(1) : target;
				String prefix = '';
				for (final String part in body.split('/')) {
					if (part.isEmpty) continue;
					prefix = '$prefix/$part';
					paths.add(prefix);
				}
			}
		}
		final List<Entity> crumbs = <Entity>[];
		Entity? previous;
		for (final String item in paths) {
			Entity? found;
			if (anchor != null && anchor.root == item) found = anchor;
			if (found == null) {
				Entity? node = place;
				while (node != null) {
					if (node.root == item) {
						found = node;
						break;
					}
					node = node.parent;
				}
			}
			if (found == null && place == null && root == item) found = this;
			if (found == null && previous != null) {
				for (final Entity child in previous.entities) {
					if (child.root != item) continue;
					found = child;
					break;
				}
			}
			if (found == null) {
				for (final Entity entry in sidebars) {
					if (entry.root != item) continue;
					found = entry;
					break;
				}
			}
			if (found == null) {
				final Entity created = Entity();
				created.type = DirectoryType.folder;
				created.icon = null;
				created.root = item;
				created.title = item == '/' ? '/' : item.split('/').last;
				created.parent = previous;
				found = created;
			}
			crumbs.add(found);
			previous = found;
		}
		return crumbs;
	}
}
