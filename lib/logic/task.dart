import 'dart:collection';
import 'dart:io';
import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/entity.dart';
import 'package:tpexplorer/logic/logic.dart';

enum TaskType {
	none,
	copy,
	move,
	create,
	delete,
}

class Task {
	TaskType type = TaskType.none;
	String src = '';
	String dst = '';
	Task({required this.type, required this.src, required this.dst});

	Widget row() {
		final String path = dst.isEmpty ? src : dst;
		final String name = path.split('/').last;
		String label = '';
		IconData icon = Icons.insert_drive_file_outlined;
		if (type == TaskType.copy) {
			label = '复制';
			icon = Icons.copy;
		}
		if (type == TaskType.move) {
			label = '剪切';
			icon = Icons.content_cut;
		}
		if (type == TaskType.create) {
			label = '创建';
			icon = Icons.create_new_folder_outlined;
		}
		if (type == TaskType.delete) {
			label = '删除';
			icon = Icons.delete_outline;
		}
		final String line = label.isEmpty ? path : '$label · $path';
		return Padding(
			padding: const EdgeInsets.symmetric(vertical: 6),
			child: Row(
				children: [
					Icon(icon, size: 28),
					const SizedBox(width: 10),
					Expanded(
						child: Column(
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
								const SizedBox(height: 2),
								Text(line, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: Colors.grey[700])),
							],
						),
					),
				],
			),
		);
	}
}

class TaskQueue {
	Queue<Task> tasks = Queue<Task>();
	List<Entity> entities = <Entity>[];
	TaskType type = TaskType.none;
	bool open = false;
	bool held = false;

	void copy() {
		final folder = (current ?? tabs.first).place ?? (current ?? tabs.first);
		if (folder.picked.isEmpty) return;
		entities = <Entity>[];
		for (final Entity entity in folder.entities) {
			if (folder.picked.contains(entity.root) == false) continue;
			entities.add(entity);
		}
		type = TaskType.copy;
		tapah.EventManager().call(tapah.SceneID.mainpage, tapah.EventType.clip);
	}

	void cut() {
		final folder = (current ?? tabs.first).place ?? (current ?? tabs.first);
		if (folder.picked.isEmpty) return;
		entities = <Entity>[];
		for (final Entity entity in folder.entities) {
			if (folder.picked.contains(entity.root) == false) continue;
			entities.add(entity);
		}
		type = TaskType.move;
		tapah.EventManager().call(tapah.SceneID.mainpage, tapah.EventType.clip);
	}

	Future<void> replace(String dst) async {
		for (final Entity entity in entities) {
			if (entity.root.isEmpty) continue;
			final String name = entity.root.split('/').last;
			final String target = dst == '/' ? '/$name' : '$dst/$name';
			final FileSystemEntityType kind = await FileSystemEntity.type(target, followLinks: false);
			if (kind == FileSystemEntityType.notFound) continue;
			tasks.add(Task(type: TaskType.delete, src: target, dst: target));
		}
		await add(dst);
	}

	Future<void> add(String dst) async {
		if (entities.isEmpty || type == TaskType.none) return;
		try {
			for (final Entity entity in entities) {
				final String src = entity.root;
				if (src.isEmpty) continue;
				final String name = src.split('/').last;
				final String target = dst == '/' ? '/$name' : '$dst/$name';
				if (entity.type != DirectoryType.folder) {
					tasks.add(Task(type: type, src: src, dst: target));
					continue;
				}
				tasks.add(Task(type: TaskType.create, src: src, dst: target));
				final List<FileSystemEntity> found = await Directory(src).list(recursive: true, followLinks: false).toList();
				found.sort((FileSystemEntity a, FileSystemEntity b) => a.path.split('/').length.compareTo(b.path.split('/').length));
				for (final FileSystemEntity item in found) {
					if (item is! File && item is! Directory) continue;
					final String relative = item.path.substring(src.length);
					final String childDst = target == '/' ? relative : '$target$relative';
					if (item is Directory) {
						tasks.add(Task(type: TaskType.create, src: item.path, dst: childDst));
						continue;
					}
					tasks.add(Task(type: type, src: item.path, dst: childDst));
				}
			}
		} finally {
			open = true;
			held = false;
			tapah.EventManager().call(tapah.SceneID.none, tapah.EventType.task);
		}
	}
}

TaskQueue taskQueue = TaskQueue();
final GlobalKey taskButtonKey = GlobalKey();
