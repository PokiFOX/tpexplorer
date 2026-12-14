import 'package:flutter/material.dart';

class MaterialButton extends StatelessWidget {
	const MaterialButton({
		super.key,
		required this.child,
		required this.onTap,
		this.onDoubleTap,
		this.padding,
		this.color,
		this.hover,
		this.focus,
		this.borderRadius,
		this.selected,
	});

	final Widget child;
	final VoidCallback onTap;
	final VoidCallback? onDoubleTap;
	final EdgeInsetsGeometry? padding;
	final Color? color;
	final Color? hover;
	final Color? focus;
	final double? borderRadius;
	final bool? selected;

	@override
	Widget build(BuildContext context) {
		Color color = this.color ?? Colors.white;
		if (selected == true) {
			color = focus ?? Colors.grey[300]!;
		}
		return Material(
			color: color,
			child: InkWell(
				onTap: onTap,
				onDoubleTap: onDoubleTap,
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
