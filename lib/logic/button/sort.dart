import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;
import 'package:tpexplorer/logic/logic.dart';

void sortChanged() {
	tapah.EventManager().call(tapah.SceneID.mainpage, tapah.EventType.view);
}

void sortName() {
	sortField = SortField.name;
	sortChanged();
}

void sortModified() {
	sortField = SortField.modified;
	sortChanged();
}

void sortType() {
	sortField = SortField.type;
	sortChanged();
}

void sortSize() {
	sortField = SortField.size;
	sortChanged();
}

void sortCreated() {
	sortField = SortField.created;
	sortChanged();
}

void sortAuthor() {
	sortField = SortField.author;
	sortChanged();
}

void sortTag() {
	sortField = SortField.tag;
	sortChanged();
}

void sortTitle() {
	sortField = SortField.title;
	sortChanged();
}

void sortAscending() {
	sortOrder = SortOrder.ascending;
	sortChanged();
}

void sortDescending() {
	sortOrder = SortOrder.descending;
	sortChanged();
}

void sortColumn(SortField field) {
	if (sortField == field) {
		sortOrder = sortOrder == SortOrder.ascending ? SortOrder.descending : SortOrder.ascending;
	} else {
		sortField = field;
		sortOrder = SortOrder.ascending;
	}
	sortChanged();
}

void groupName() {
	groupField = groupField == SortField.name ? null : SortField.name;
	sortChanged();
}

void groupModified() {
	groupField = groupField == SortField.modified ? null : SortField.modified;
	sortChanged();
}

void groupType() {
	groupField = groupField == SortField.type ? null : SortField.type;
	sortChanged();
}

void groupSize() {
	groupField = groupField == SortField.size ? null : SortField.size;
	sortChanged();
}

void groupCreated() {
	groupField = groupField == SortField.created ? null : SortField.created;
	sortChanged();
}

void groupAuthor() {
	groupField = groupField == SortField.author ? null : SortField.author;
	sortChanged();
}

void groupTag() {
	groupField = groupField == SortField.tag ? null : SortField.tag;
	sortChanged();
}

void groupTitle() {
	groupField = groupField == SortField.title ? null : SortField.title;
	sortChanged();
}

void groupNone() {
	if (groupField == null) return;
	groupField = null;
	sortChanged();
}
