import 'package:flutter/material.dart';

import 'package:tpexplorer/scenes/splash.dart' as scenes;
import 'package:tpexplorer/scenes/mainpage.dart' as scenes;

class TPExplorerApp extends StatelessWidget {
	const TPExplorerApp({super.key});

	@override
	Widget build(BuildContext context) {
		return MaterialApp(
			title: 'Tapah Explorer',
			home: scenes.SplashWidget(key: GlobalKey()),
			routes: {
				'/splash': (context) => scenes.SplashWidget(key: GlobalKey()),
				'/mainpage': (context) => scenes.MainPageWidget(key: GlobalKey()),
			},
		);
	}
}
