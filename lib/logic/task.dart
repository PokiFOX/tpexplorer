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
				tasks.add(Task(type: type, src: src, dst: target));
				final List<FileSystemEntity> found = await Directory(src).list(recursive: true, followLinks: false).toList();
				found.sort((FileSystemEntity a, FileSystemEntity b) => a.path.split('/').length.compareTo(b.path.split('/').length));
				for (final FileSystemEntity item in found) {
					if (item is! File && item is! Directory) continue;
					final String relative = item.path.substring(src.length);
					final String childDst = target == '/' ? relative : '$target$relative';
					if (item is Directory) tasks.add(Task(type: TaskType.create, src: item.path, dst: childDst));
					tasks.add(Task(type: type, src: item.path, dst: childDst));
				}
			}
		} finally {
			tapah.EventManager().call(tapah.SceneID.task, tapah.EventType.task);
		}
	}
}

TaskQueue taskQueue = TaskQueue();
