import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/logic.dart';

void viewChanged() {
	tapah.EventManager().call(tapah.SceneID.mainpage, tapah.EventType.view);
}

void viewExtralarge() {
	viewMode = ViewMode.extralarge;
	viewChanged();
}

void viewLarge() {
	viewMode = ViewMode.large;
	viewChanged();
}

void viewMedium() {
	viewMode = ViewMode.medium;
	viewChanged();
}

void viewSmall() {
	viewMode = ViewMode.small;
	viewChanged();
}

void viewList() {
	viewMode = ViewMode.list;
	viewChanged();
}

void viewDetails() {
	viewMode = ViewMode.details;
	viewChanged();
}

void viewTiles() {
	viewMode = ViewMode.tiles;
	viewChanged();
}

void viewContent() {
	viewMode = ViewMode.content;
	viewChanged();
}

void viewPaneDetails() {
	viewPane = viewPane == ViewPane.details ? ViewPane.none : ViewPane.details;
	viewChanged();
}

void viewPanePreview() {
	viewPane = viewPane == ViewPane.preview ? ViewPane.none : ViewPane.preview;
	viewChanged();
}

void showNavigation() {
	final int index = ViewShow.navigation.index;
	viewShow[index] = !viewShow[index];
	viewChanged();
}

void showCompact() {
	final int index = ViewShow.compact.index;
	viewShow[index] = !viewShow[index];
	viewChanged();
}

void showCheckbox() {
	final int index = ViewShow.checkbox.index;
	viewShow[index] = !viewShow[index];
	viewChanged();
}

void showFileextension() {
	final int index = ViewShow.fileextension.index;
	viewShow[index] = !viewShow[index];
	viewChanged();
}

void showHidden() {
	final int index = ViewShow.hidden.index;
	viewShow[index] = !viewShow[index];
	viewChanged();
}
