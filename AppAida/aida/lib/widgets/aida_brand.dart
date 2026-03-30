import "package:flutter/material.dart";

import "../theme/aida_theme.dart";

/// Marca tipográfica con gradiente (equivalente visual a NameLogo en aida-web).
class AidaWordmark extends StatelessWidget {
	const AidaWordmark({super.key, this.fontSize = 34});

	final double fontSize;

	@override
	Widget build(BuildContext context) {
		return ShaderMask(
			blendMode: BlendMode.srcIn,
			shaderCallback: (b) => const LinearGradient(
				colors: [AidaColors.azul600, AidaColors.violeta600],
			).createShader(b),
			child: Text(
				"A.I.D.A",
				textAlign: TextAlign.center,
				style: TextStyle(
					fontSize: fontSize,
					fontWeight: FontWeight.w900,
					letterSpacing: 0.5,
					height: 1.05,
					color: Colors.white,
				),
			),
		);
	}
}

/// Isotipo en tarjeta (sustituye la “A” plana cuando no hay PNG en assets).
class AidaLogoMark extends StatelessWidget {
	const AidaLogoMark({super.key, this.size = 56});

	final double size;

	@override
	Widget build(BuildContext context) {
		return Container(
			width: size,
			height: size,
			decoration: BoxDecoration(
				borderRadius: BorderRadius.circular(14),
				gradient: const LinearGradient(
					begin: Alignment.topLeft,
					end: Alignment.bottomRight,
					colors: [Color(0xFFDBEAFE), Color(0xFFEDE9FE)],
				),
				border: Border.all(color: AidaColors.borde),
				boxShadow: [
					BoxShadow(
						color: AidaColors.azul600.withOpacity(0.12),
						blurRadius: 12,
						offset: const Offset(0, 4),
					),
				],
			),
			alignment: Alignment.center,
			child: ShaderMask(
				blendMode: BlendMode.srcIn,
				shaderCallback: (b) => const LinearGradient(
					colors: [AidaColors.azul600, AidaColors.violeta600],
				).createShader(b),
				child: Text(
					"A",
					style: TextStyle(
						fontSize: size * 0.46,
						fontWeight: FontWeight.w900,
						color: Colors.white,
					),
				),
			),
		);
	}
}
