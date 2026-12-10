import 'package:flutter/material.dart';

class MaterialButton extends StatelessWidget {
	const MaterialButton({
		super.key,
		required this.child,
		required this.onTap,
		this.padding,
		this.color,
		this.hover,
		this.borderRadius,
	});

	final Widget child;
	final VoidCallback onTap;
	final EdgeInsetsGeometry? padding;
	final Color? color;
	final Color? hover;
	final double? borderRadius;

	@override
	Widget build(BuildContext context) {
		return Material(
			color: color ?? Colors.white,
			child: InkWell(
				onTap: onTap,
				borderRadius: BorderRadius.circular(borderRadius ?? 5),
				hoverColor: hover ?? Colors.grey[200],
				child: Container(
					padding: padding,
					child: child,
				),
			),
		);
	}
}
