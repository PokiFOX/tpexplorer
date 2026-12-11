import 'dart:ffi';
import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/enum.dart';

class EventInfo {
	SceneID sceneid = SceneID.none;
	late Key key;
	int count = 1;
	Map<EventType, Function> list = {};
	EventInfo(this.sceneid, this.key);
	void add(EventType event, Function function) {
		list[event] = function;
	}
	void del(EventType event) {
		list.remove(event);
	}
}

class EventManager {
	static final EventManager singleten = EventManager.internal();

	Map<SceneID, EventInfo> eventmap = {};
	EventManager.internal();
	factory EventManager() {
		return singleten;
	}
	void init(SceneID sceneid, Key key) {
		final EventInfo? info = eventmap[sceneid];
		if (info != null) {
			info.count += 1;
			return;
		}
		eventmap[sceneid] = EventInfo(sceneid, key);
	}
	void uninit(SceneID sceneid) {
		final EventInfo? info = eventmap[sceneid];
		if (info == null) return;
		info.count -= 1;
		if (info.count <= 0) eventmap.remove(sceneid);
	}
	void add(SceneID sceneid, EventType event, Function function) {
		if (eventmap.containsKey(sceneid) == false) return;
		eventmap[sceneid]!.add(event, function);
	}
	void del(SceneID sceneid, {EventType event = EventType.none} ) {
		if (eventmap.containsKey(sceneid) == false) return;
		if (event == EventType.none) {
			eventmap.remove(sceneid);
		}
		else {
			eventmap[sceneid]!.del(event);
		}
	}
	void call(SceneID sceneid, EventType event, [List<dynamic>? param]) {
		if (sceneid == SceneID.none) {
			for (var scene in eventmap.values) {
				if (scene.list.containsKey(event)) {
					Function.apply(scene.list[event]!, param);
				}
			}
		}
		else {
			if (eventmap.containsKey(sceneid) == false) return;
			if (eventmap[sceneid]!.list.containsKey(event) == false) return;
			Function.apply(eventmap[sceneid]!.list[event]!, param);
		}
	}
}

mixin class Callback {
	SceneID sceneid = SceneID.none;
	final GlobalKey sceneKey = GlobalKey();
	void initCallback(SceneID sceneid) {
		this.sceneid = sceneid;
		EventManager().init(sceneid, sceneKey);
	}
	void uninitCallback() {
		EventManager().uninit(sceneid);
	}
	void addCallback(EventType event, Function function) {
		EventManager().add(sceneid, event, function);
	}
	void delCallback({EventType event = EventType.none} ) {
		EventManager().del(sceneid, event: event);
	}
	void callback(SceneID sceneid, EventType event, [List<dynamic>? param]) {
		EventManager().call(sceneid, event, param);
	}
}

final class Passwd extends Struct {
	external Pointer<Char> pwName;
	external Pointer<Char> pwPasswd;
	@Uint32()
	external int pwUid;
	@Uint32()
	external int pwGid;
	@Long()
	external int pwChange;
	external Pointer<Char> pwClass;
	external Pointer<Char> pwGecos;
	external Pointer<Char> pwDir;
	external Pointer<Char> pwShell;
	@Long()
	external int pwExpire;
}

class SidebarEntry {
	const SidebarEntry({required this.name, this.path, this.color});

	final String name;
	final String? path;
	final int? color;
}
