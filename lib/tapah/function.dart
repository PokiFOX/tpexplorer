import 'dart:ffi';
import 'dart:io' show Platform;

import 'package:tpexplorer/tapah/class.dart';

String readCString(Pointer<Char> pointer) {
	final List<int> codes = [];
	var index = 0;
	while (true) {
		final int byte = pointer[index];
		if (byte == 0) break;
		codes.add(byte);
		index += 1;
	}
	return String.fromCharCodes(codes);
}

String getHomeDirectory() {
	final DynamicLibrary lib = DynamicLibrary.open('/usr/lib/libSystem.B.dylib');
	final int Function() getuid = lib.lookupFunction<Uint32 Function(), int Function()>('getuid');
	final Pointer<Passwd> Function(int) getpwuid = lib.lookupFunction<Pointer<Passwd> Function(Uint32), Pointer<Passwd> Function(int)>('getpwuid');
	final Pointer<Passwd> passwd = getpwuid(getuid());
	if (passwd == nullptr) return Platform.environment['HOME'] ?? '';
	return readCString(passwd.ref.pwDir);
}
