import "dart:io";
import "dart:typed_data";

import "package:camera/camera.dart";
import "package:flutter/material.dart";
import "package:permission_handler/permission_handler.dart";

import "../../services/imagen_rotar.dart";
import "../../services/ocr/aida_ocr_client.dart";
import "../../theme/aida_theme.dart";

class CameraCaptureScreen extends StatefulWidget {
	const CameraCaptureScreen({
		super.key,
		required this.ocrClient,
		required this.esPlantilla,
	});

	final AidaOcrClient ocrClient;
	final bool esPlantilla;

	@override
	State<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends State<CameraCaptureScreen> {
	CameraController? _ctrl;
	List<CameraDescription> _cams = [];
	int _indiceCamara = 0;
	int _rotacionGrados = 0;
	final List<Uint8List> _paginas = [];
	bool _inicializando = true;
	bool _capturando = false;
	String? _error;

	@override
	void initState() {
		super.initState();
		_iniciar();
	}

	Future<void> _iniciar() async {
		final st = await Permission.camera.request();
		if (!st.isGranted) {
			setState(() {
				_error = "Se necesita permiso de cámara.";
				_inicializando = false;
			});
			return;
		}
		try {
			_cams = await availableCameras();
			if (_cams.isEmpty) {
				setState(() {
					_error = "No hay cámaras disponibles.";
					_inicializando = false;
				});
				return;
			}
			_indiceCamara = _cams.indexWhere((c) => c.lensDirection == CameraLensDirection.back);
			if (_indiceCamara < 0) {
				_indiceCamara = 0;
			}
			await _abrirCamara(_indiceCamara);
		} catch (e) {
			setState(() {
				_error = e.toString();
				_inicializando = false;
			});
		}
	}

	Future<void> _abrirCamara(int i) async {
		await _ctrl?.dispose();
		_ctrl = null;
		if (i < 0 || i >= _cams.length) {
			return;
		}
		final c = CameraController(
			_cams[i],
			ResolutionPreset.high,
			enableAudio: false,
			imageFormatGroup: ImageFormatGroup.jpeg,
		);
		await c.initialize();
		if (!mounted) {
			await c.dispose();
			return;
		}
		setState(() {
			_ctrl = c;
			_indiceCamara = i;
			_inicializando = false;
		});
	}

	void _cambiarCamara() {
		if (_cams.length < 2) {
			return;
		}
		final siguiente = (_indiceCamara + 1) % _cams.length;
		setState(() => _inicializando = true);
		_abrirCamara(siguiente);
	}

	void _rotar() {
		setState(() => _rotacionGrados = (_rotacionGrados + 90) % 360);
	}

	Future<void> _foto() async {
		final c = _ctrl;
		if (c == null || !c.value.isInitialized || _capturando) {
			return;
		}
		setState(() => _capturando = true);
		try {
			final shot = await c.takePicture();
			final raw = await File(shot.path).readAsBytes();
			final rot = rotarJpeg(raw, _rotacionGrados);
			final prep = await widget.ocrClient.prepare(
				rot,
				esPlantilla: widget.esPlantilla,
				corregirPerspectiva: true,
			);
			if (mounted) {
				setState(() => _paginas.add(prep));
			}
		} catch (e) {
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					SnackBar(content: Text("Error al capturar: $e")),
				);
			}
		} finally {
			if (mounted) {
				setState(() => _capturando = false);
			}
		}
	}

	void _continuar() {
		if (_paginas.isEmpty) {
			ScaffoldMessenger.of(context).showSnackBar(
				const SnackBar(content: Text("Captura al menos una página.")),
			);
			return;
		}
		Navigator.pop(context, List<Uint8List>.from(_paginas));
	}

	@override
	void dispose() {
		_ctrl?.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			backgroundColor: Colors.black,
			appBar: AppBar(
				backgroundColor: Colors.black,
				foregroundColor: Colors.white,
				leading: IconButton(
					icon: const Icon(Icons.arrow_back_rounded),
					onPressed: () => Navigator.pop(context),
				),
				title: const Text("Escaner", style: TextStyle(fontWeight: FontWeight.w800)),
			),
			body: _error != null
				? Center(child: Text(_error!, style: const TextStyle(color: Colors.white)))
				: _inicializando || _ctrl == null || !_ctrl!.value.isInitialized
					? const Center(child: CircularProgressIndicator(color: Colors.white))
					: Column(
						children: [
							Expanded(
								child: Stack(
									fit: StackFit.expand,
									children: [
										CameraPreview(_ctrl!),
										if (_rotacionGrados != 0)
											Positioned(
												left: 8,
												top: 8,
												child: Container(
													padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
													decoration: BoxDecoration(
														color: Colors.black54,
														borderRadius: BorderRadius.circular(8),
													),
													child: Text(
														"Rotación al capturar: $_rotacionGrados°",
														style: const TextStyle(color: Colors.white, fontSize: 11),
													),
												),
											),
										if (_paginas.isNotEmpty)
											Positioned(
												right: 12,
												bottom: 12,
												child: Column(
													crossAxisAlignment: CrossAxisAlignment.end,
													children: [
														CircleAvatar(
															backgroundColor: AidaColors.pestanaActiva,
															child: Text(
																"${_paginas.length}",
																style: const TextStyle(
																	color: Colors.white,
																	fontWeight: FontWeight.w800,
																),
															),
														),
														const SizedBox(height: 8),
														FilledButton(
															onPressed: _continuar,
															style: FilledButton.styleFrom(
																backgroundColor: AidaColors.azul600,
															),
															child: const Text("Continuar"),
														),
													],
												),
											),
									],
								),
							),
							Container(
								color: Colors.black,
								padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
								child: Row(
									mainAxisAlignment: MainAxisAlignment.spaceEvenly,
									children: [
										_iconCirculo(
											icon: Icons.cameraswitch_rounded,
											label: "Cámara",
											onTap: _cambiarCamara,
										),
										_iconCirculo(
											icon: Icons.camera_rounded,
											label: "Foto",
											grande: true,
											cargando: _capturando,
											onTap: _foto,
										),
										_iconCirculo(
											icon: Icons.rotate_right_rounded,
											label: "Girar",
											onTap: _rotar,
										),
									],
								),
							),
						],
					),
		);
	}

	static Widget _iconCirculo({
		required IconData icon,
		required String label,
		required VoidCallback onTap,
		bool grande = false,
		bool cargando = false,
	}) {
		final sz = grande ? 72.0 : 52.0;
		return Column(
			mainAxisSize: MainAxisSize.min,
			children: [
				Material(
					color: grande ? Colors.white : Colors.white24,
					shape: const CircleBorder(),
					child: InkWell(
						customBorder: const CircleBorder(),
						onTap: cargando ? null : onTap,
						child: SizedBox(
							width: sz,
							height: sz,
							child: cargando
								? const Padding(
										padding: EdgeInsets.all(16),
										child: CircularProgressIndicator(strokeWidth: 2),
									)
								: Icon(icon, color: grande ? Colors.black : Colors.white, size: grande ? 36 : 26),
						),
					),
				),
				const SizedBox(height: 6),
				Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
			],
		);
	}
}
