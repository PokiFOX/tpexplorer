import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:tpexplorer/tapah/class.dart';

Dio dio = Dio();
GlobalKey<NavigatorState>? globalkey = GlobalKey();
final Map<String, Future<Uint8List?>> folderIconTasks = {};
List<SidebarEntry> favoriteFolders = <SidebarEntry>[];
List<SidebarEntry> locations = <SidebarEntry>[];
List<SidebarEntry> sidebarTags = <SidebarEntry>[];
List<String> computers = <String>[];
List<String> recents = <String>[];
Map<String, List<String>> tagged = <String, List<String>>{};
