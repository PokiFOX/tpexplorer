import 'package:tpexplorer/tapah/function.dart' as tapah;

class Directory {
	Directory();
	String root = tapah.getHomeDirectory();
}

List<Directory> tabs = [Directory()];
Directory? current;
