class Directory {
	Directory(this.root);

	final String root;
}

List<Directory> tabs = [Directory('此电脑')];
Directory? current;