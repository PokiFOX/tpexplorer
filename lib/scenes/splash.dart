import 'package:flutter/material.dart';

import 'package:tpexplorer/tapah/class.dart' as tapah;
import 'package:tpexplorer/tapah/enum.dart' as tapah;

class SplashWidget extends StatefulWidget {
	const SplashWidget({super.key});

	@override
	State<SplashWidget> createState() => SplashState();
}

class SplashState extends State<SplashWidget> with tapah.Callback {
	@override
	void initState() {
		super.initState();
		WidgetsBinding.instance.addPostFrameCallback((_) async {
			if (mounted == false) return;
			await Future.delayed(const Duration(seconds: 1));
			if (!mounted) return;
			Navigator.of(context).pushReplacementNamed('/mainpage');
		});
		initCallback(tapah.SceneID.splash);
	}

	@override
	void dispose() {
		uninitCallback();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			body: Center(
				child: Image.asset('assets/tapahtech.png'),
			),
		);
	}
}