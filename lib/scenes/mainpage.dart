import 'package:flutter/material.dart';

class MainPageWidget extends StatefulWidget {
	const MainPageWidget({super.key});

	@override
	State<MainPageWidget> createState() => MainPageState();
}

class MainPageState extends State<MainPageWidget> {
	@override
	void initState() {
		super.initState();
	}

	@override
	void dispose() {
		super.dispose();
	}


	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(
				title: Text('Tapah Explorer'),
			),
			body: Center(
				child: Text('Tapah Explorer'),
			),
		);
	}
}