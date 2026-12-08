import 'package:flutter/material.dart';

import 'package:tpexplorer/scenes/splash.dart' as scenes;
import 'package:tpexplorer/scenes/mainpage.dart' as scenes;

class TPExplorerApp extends StatelessWidget {
	const TPExplorerApp({super.key});

	@override
	Widget build(BuildContext context) {
		return MaterialApp(
			title: 'Tapah Explorer',
			theme: ThemeData(
				brightness: Brightness.light,
				scaffoldBackgroundColor: Colors.white,
				colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0078D4), brightness: Brightness.light),
			),
			home: const scenes.SplashWidget(),
			routes: {
				'/splash': (context) => const scenes.SplashWidget(),
				'/mainpage': (context) => const scenes.MainPageWidget(),
			},
		);
	}
}
