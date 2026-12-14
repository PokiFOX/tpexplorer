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
ViewMode viewMode = ViewMode.details;
ViewPane viewPane = ViewPane.none;
List<bool> viewShow = List<bool>.filled(ViewShow.values.length, false)..[ViewShow.navigation.index] = true;
SortField sortField = SortField.name;
SortOrder sortOrder = SortOrder.ascending;
SortField? groupField;
