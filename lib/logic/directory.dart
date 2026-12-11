import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/function.dart' as tapah;

enum DirectoryType {
	folder,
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

class Directory {
	Directory();
	DirectoryType type = DirectoryType.home;
	String root = tapah.getHomeDirectory();
	String title = '';
	int? color;
	Widget? icon = const Icon(Icons.home_outlined, size: 18);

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

List<Directory> tabs = [Directory()];
List<Directory> sidebars = <Directory>[];
Directory? current;
