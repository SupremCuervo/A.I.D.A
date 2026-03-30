import "dart:typed_data";

import "package:flutter/material.dart";

import "../../services/orientador_api.dart";
import "../../theme/aida_theme.dart";

class PlantillaPublishScreen extends StatefulWidget {
	const PlantillaPublishScreen({
		super.key,
		required this.orientadorApi,
		required this.pdfBytes,
		required this.nombreSugerido,
	});

	final OrientadorApi orientadorApi;
	final Uint8List pdfBytes;
	final String nombreSugerido;

	@override
	State<PlantillaPublishScreen> createState() => _PlantillaPublishScreenState();
}

class _PlantillaPublishScreenState extends State<PlantillaPublishScreen> {
	final _titulo = TextEditingController();
	bool _guardando = false;
	String? _error;

	@override
	void initState() {
		super.initState();
		var base = widget.nombreSugerido.replaceAll(RegExp(r"\.pdf\$", caseSensitive: false), "").trim();
		if (base.length > 180) {
			base = base.substring(0, 180);
		}
		_titulo.text = base.isEmpty ? "Plantilla escaneada" : base;
	}

	@override
	void dispose() {
		_titulo.dispose();
		super.dispose();
	}

	Future<void> _guardar() async {
		setState(() {
			_error = null;
			_guardando = true;
		});
		try {
			await widget.orientadorApi.publicarPlantilla(
				titulo: _titulo.text.trim(),
				pdfBytes: widget.pdfBytes,
				nombreArchivo: widget.nombreSugerido,
			);
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					const SnackBar(
						content: Text(
							"Plantilla guardada. Para definir campos sobre el PDF usa el panel web.",
						),
					),
				);
				Navigator.pop(context);
			}
		} catch (e) {
			setState(() => _error = e.toString());
		} finally {
			if (mounted) {
				setState(() => _guardando = false);
			}
		}
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(
				title: const Text("Publicar plantilla", style: TextStyle(fontWeight: FontWeight.w800)),
			),
			body: Padding(
				padding: const EdgeInsets.all(20),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.stretch,
					children: [
						const Text(
							"Título de la plantilla",
							style: TextStyle(fontWeight: FontWeight.w700),
						),
						const SizedBox(height: 8),
						TextField(
							controller: _titulo,
							decoration: const InputDecoration(hintText: "Nombre visible en el listado"),
						),
						const SizedBox(height: 16),
						const Text(
							"El PDF se sube al servidor. La definición de campos arrastrables se completa en aida-web.",
							style: TextStyle(fontSize: 13, color: AidaColors.textoSecundario),
						),
						if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: const TextStyle(color: Colors.red))),
						const Spacer(),
						FilledButton(
							onPressed: _guardando ? null : _guardar,
							style: FilledButton.styleFrom(backgroundColor: AidaColors.violeta600),
							child: _guardando
								? const SizedBox(
										height: 22,
										width: 22,
										child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
									)
								: const Text("Guardar plantilla"),
						),
					],
				),
			),
		);
	}
}
