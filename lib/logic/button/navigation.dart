import 'package:tpexplorer/logic/logic.dart';

void back() {
	(current ?? tabs.first).back();
}

void forward() {
	(current ?? tabs.first).forward();
}

void up() {
	(current ?? tabs.first).up();
}

void refresh() {
	(current ?? tabs.first).refresh();
}
