import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Dio dio = Dio();
GlobalKey<NavigatorState>? globalkey = GlobalKey();
final Map<String, Future<Uint8List?>> folderIconTasks = {};
