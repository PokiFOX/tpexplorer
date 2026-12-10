import 'package:tpexplorer/tapah/function.dart' as tapah;

class Directory {
	Directory();
	String root = tapah.getHomeDirectory();

	List<String> pathlist() {
		final List<String> list = root.split('/');
		if (list.isEmpty) return [];
		if (list.length == 1) return ['/'];
		return list.sublist(1);
	}

	List<String> segments() {
		return pathlist().where((String part) => part.isNotEmpty).toList();
	}
}

List<Directory> tabs = [Directory()];
Directory? current;
