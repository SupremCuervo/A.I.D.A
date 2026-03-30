import "dart:io";
import "dart:typed_data";

import "package:cunning_document_scanner/cunning_document_scanner.dart";
import "package:flutter/material.dart";

import "../../services/ocr/aida_ocr_client.dart";
import "../../services/orientador_api.dart";
import "../../theme/aida_theme.dart";
import "camera_capture_screen.dart";
import "pdf_compose_screen.dart";

class ScannerHomeScreen extends StatelessWidget {
	const ScannerHomeScreen({super.key, required this.orientadorApi, required this.ocrClient});

	final OrientadorApi orientadorApi;
	final AidaOcrClient ocrClient;

	Future<List<Uint8List>?> _escanearNativo(BuildContext context, {required bool esPlantilla}) async {
		try {
			final paths = await CunningDocumentScanner.getPictures(
				noOfPages: 30,
				isGalleryImportAllowed: true,
			);
			if (paths == null || paths.isEmpty) {
				return null;
			}
			if (!context.mounted) {
				return null;
			}
			final ocrActivo = ocrClient.isConfigured;
			final n = paths.length;
			showDialog<void>(
				context: context,
				barrierDismissible: false,
				builder: (ctx) => PopScope(
					canPop: false,
					child: AlertDialog(
						title: const Text("Procesando escaneo"),
						content: Column(
							mainAxisSize: MainAxisSize.min,
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								const LinearProgressIndicator(),
								const SizedBox(height: 16),
								Text(
									ocrActivo
										? "Tienes AIDA_OCR_API_BASE: cada página se envía a /ocr/prepare y la app usa la imagen que devuelve el servidor (p. ej. binarizada). "
											"Puede tardar varios segundos por página según red y servidor.\n\n"
											"Páginas: $n."
										: "Sin AIDA_OCR_API_BASE no hay llamada al OCR: se usan las fotos del escáner tal cual (sin mejora remota).\n\n"
											"Páginas: $n.",
									style: const TextStyle(fontSize: 14, height: 1.35),
								),
							],
						),
					),
				),
			);
			final out = <Uint8List>[];
			try {
				for (final path in paths) {
					final raw = await File(path).readAsBytes();
					final prep = await ocrClient.prepare(
						raw,
						esPlantilla: esPlantilla,
						corregirPerspectiva: false,
					);
					out.add(prep);
				}
			} finally {
				if (context.mounted) {
					Navigator.of(context, rootNavigator: true).pop();
				}
			}
			return out;
		} catch (e) {
			if (context.mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					SnackBar(content: Text("No se pudo leer el escaneo: $e")),
				);
			}
			return null;
		}
	}

	Future<void> _abrirFlujoPdf(BuildContext context, {required bool esPlantilla}) async {
		var paginas = await _escanearNativo(context, esPlantilla: esPlantilla);
		if (!context.mounted) {
			return;
		}
		if (paginas == null || paginas.isEmpty) {
			final usarCamaraSimple = await showDialog<bool>(
				context: context,
				builder: (ctx) => AlertDialog(
					title: const Text("Escaneo"),
					content: const Text(
						"¿Quieres usar la cámara simple de la app? (Sin recorte automático del documento.)",
					),
					actions: [
						TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancelar")),
						FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Sí, cámara simple")),
					],
				),
			);
			if (usarCamaraSimple != true || !context.mounted) {
				return;
			}
			paginas = await Navigator.push<List<Uint8List>>(
				context,
				MaterialPageRoute(
					builder: (_) => CameraCaptureScreen(
						ocrClient: ocrClient,
						esPlantilla: esPlantilla,
					),
				),
			);
		}
		if (!context.mounted) {
			return;
		}
		final listaPaginas = paginas;
		if (listaPaginas == null || listaPaginas.isEmpty) {
			return;
		}
		await Navigator.push<void>(
			context,
			MaterialPageRoute(
				builder: (_) => PdfComposeScreen(
					orientadorApi: orientadorApi,
					ocrClient: ocrClient,
					jpegsIniciales: listaPaginas,
					esPlantilla: esPlantilla,
				),
			),
		);
	}

	@override
	Widget build(BuildContext context) {
		return LayoutBuilder(
			builder: (context, c) {
				final ancho = c.maxWidth - 40;
				final lado = ancho.clamp(200.0, 320.0);
				return SingleChildScrollView(
					padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
					child: Column(
						mainAxisAlignment: MainAxisAlignment.center,
						crossAxisAlignment: CrossAxisAlignment.center,
						children: [
							const Text(
								"Escaneo con cámara",
								textAlign: TextAlign.center,
								style: TextStyle(
									fontSize: 20,
									fontWeight: FontWeight.w800,
									color: AidaColors.textoPrincipal,
								),
							),
							const SizedBox(height: 8),
							const Text(
								"Primero se abre el escáner de documento (recorte automático tipo escáner). "
								"Cada página se envía a tu API OCR en /ocr/prepare para mejorar contraste. "
								"Luego AIDA arma el PDF.",
								textAlign: TextAlign.center,
								style: TextStyle(
									fontSize: 13,
									color: AidaColors.textoSecundario,
								),
							),
							if (!ocrClient.isConfigured) ...[
								const SizedBox(height: 8),
								const Text(
									"Sin AIDA_OCR_API_BASE las fotos se usan tal cual (sin pasar por /ocr/prepare).",
									textAlign: TextAlign.center,
									style: TextStyle(fontSize: 12, color: Colors.orange),
								),
							],
							const SizedBox(height: 28),
							Center(
								child: _botonCuadrado(
									lado: lado,
									titulo: "Escanear y Crear archivo PDF",
									colorBorde: AidaColors.violeta600,
									sombra: const Color(0xFFE9D5FF),
									icono: Icons.document_scanner_outlined,
									onTap: () => _abrirFlujoPdf(context, esPlantilla: false),
								),
							),
							const SizedBox(height: 22),
							Center(
								child: _botonCuadrado(
									lado: lado,
									titulo: "Escanear y Crear Plantilla",
									colorBorde: const Color(0xFFDC2626),
									sombra: const Color(0xFFFECACA),
									icono: Icons.description_outlined,
									onTap: () => _abrirFlujoPdf(context, esPlantilla: true),
								),
							),
						],
					),
				);
			},
		);
	}

	static Widget _botonCuadrado({
		required double lado,
		required String titulo,
		required Color colorBorde,
		required Color sombra,
		required IconData icono,
		required VoidCallback onTap,
	}) {
		return Material(
			elevation: 6,
			shadowColor: colorBorde.withOpacity(0.2),
			borderRadius: BorderRadius.circular(20),
			color: Colors.white,
			child: InkWell(
				borderRadius: BorderRadius.circular(20),
				onTap: onTap,
				child: SizedBox(
					width: lado,
					height: lado,
					child: DecoratedBox(
						decoration: BoxDecoration(
							borderRadius: BorderRadius.circular(20),
							border: Border.all(color: colorBorde, width: 3),
							boxShadow: [
								BoxShadow(
									color: sombra,
									offset: const Offset(0, 6),
									blurRadius: 0,
								),
							],
						),
						child: Padding(
							padding: const EdgeInsets.all(14),
							child: Column(
								mainAxisAlignment: MainAxisAlignment.center,
								children: [
									Icon(icono, size: lado * 0.28, color: colorBorde),
									const SizedBox(height: 12),
									Text(
										titulo,
										textAlign: TextAlign.center,
										maxLines: 3,
										overflow: TextOverflow.ellipsis,
										style: const TextStyle(
											fontSize: 15,
											fontWeight: FontWeight.w800,
											height: 1.2,
											color: AidaColors.textoPrincipal,
										),
									),
								],
							),
						),
					),
				),
			),
		);
	}
}
