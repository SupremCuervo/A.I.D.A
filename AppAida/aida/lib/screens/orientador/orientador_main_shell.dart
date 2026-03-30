import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../core/aida_assets.dart";
import "../../core/aida_edge_invoke.dart";
import "../../core/app_container.dart";
import "../../theme/aida_theme.dart";
import "expedientes_list_screen.dart";
import "scanner_home_screen.dart";

class OrientadorMainShell extends StatefulWidget {
	const OrientadorMainShell({super.key});

	@override
	State<OrientadorMainShell> createState() => _OrientadorMainShellState();
}

class _OrientadorMainShellState extends State<OrientadorMainShell> {
	String _email = "";
	int _pestana = 0;
	bool _esperandoSesion = true;
	String? _falloSesion;

	@override
	void initState() {
		super.initState();
		_cargarSesion();
	}

	Future<void> _cargarSesion() async {
		final back = context.read<AppContainer>();
		final api = back.orientadorApi;
		if (api == null) {
			if (mounted) {
				setState(() => _esperandoSesion = false);
			}
			return;
		}
		if (mounted) {
			setState(() {
				_esperandoSesion = true;
				_falloSesion = null;
			});
		}
		Object? ultimo;
		for (var i = 0; i < 3; i++) {
			try {
				final s = await api.sesion();
				if (mounted) {
					setState(() {
						_email = "${s["email"] ?? ""}";
						_esperandoSesion = false;
						_falloSesion = null;
					});
				}
				return;
			} catch (e) {
				ultimo = e;
				await Future<void>.delayed(const Duration(milliseconds: 200));
			}
		}
		if (!mounted) {
			return;
		}
		final msg = ultimo is AidaEdgeHttpException
			? ultimo.message
			: ultimo?.toString() ?? "Error al comprobar la sesión";
		setState(() {
			_esperandoSesion = false;
			_falloSesion = msg;
		});
	}

	Future<void> _salir() async {
		final back = context.read<AppContainer>();
		final api = back.orientadorApi;
		if (api != null) {
			try {
				await api.salir();
			} catch (_) {
				/* ignore */
			}
		}
		if (mounted) {
			Navigator.popUntil(context, (r) => r.isFirst);
		}
	}

	@override
	Widget build(BuildContext context) {
		final back = context.watch<AppContainer>();
		final api = back.orientadorApi;
		if (api == null) {
			return const Scaffold(body: Center(child: CircularProgressIndicator()));
		}
		if (_esperandoSesion) {
			return const Scaffold(
				body: Center(child: CircularProgressIndicator()),
			);
		}
		if (_falloSesion != null) {
			return Scaffold(
				backgroundColor: AidaColors.fondoClaro,
				appBar: AppBar(title: const Text("Orientador")),
				body: Center(
					child: Padding(
						padding: const EdgeInsets.all(24),
						child: Column(
							mainAxisAlignment: MainAxisAlignment.center,
							children: [
								Text(
									_falloSesion!,
									textAlign: TextAlign.center,
									style: const TextStyle(fontSize: 15, height: 1.35),
								),
								const SizedBox(height: 24),
								FilledButton(
									onPressed: _cargarSesion,
									child: const Text("Reintentar"),
								),
								const SizedBox(height: 8),
								TextButton(
									onPressed: () {
										if (Navigator.canPop(context)) {
											Navigator.pop(context);
										}
									},
									child: const Text("Volver al inicio"),
								),
							],
						),
					),
				),
			);
		}

		return Scaffold(
			backgroundColor: AidaColors.fondoClaro,
			body: SafeArea(
				child: Column(
					children: [
						_cabeceraOrientador(context),
						Padding(
							padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
							child: Row(
								children: [
									Expanded(
										child: _pestanaCabecera(
											activa: _pestana == 0,
											texto: "Escaner",
											onTap: () => setState(() => _pestana = 0),
										),
									),
									const SizedBox(width: 10),
									Expanded(
										child: _pestanaCabecera(
											activa: _pestana == 1,
											texto: "Expedientes",
											onTap: () => setState(() => _pestana = 1),
										),
									),
								],
							),
						),
						Expanded(
							child: IndexedStack(
								index: _pestana,
								children: [
									ScannerHomeScreen(orientadorApi: api, ocrClient: back.ocr),
									ExpedientesListScreen(orientadorApi: api, ocrClient: back.ocr),
								],
							),
						),
					],
				),
			),
		);
	}

	static const Color _rojoSesion = Color(0xFFDC2626);

	Widget _cabeceraOrientador(BuildContext context) {
		final email = _email.isEmpty ? "Orientador" : _email;
		final botonSalir = IconButton(
			tooltip: "Cerrar sesión",
			padding: EdgeInsets.zero,
			constraints: const BoxConstraints.tightFor(width: 34, height: 34),
			visualDensity: VisualDensity.compact,
			iconSize: 18,
			style: IconButton.styleFrom(
				backgroundColor: _rojoSesion,
				foregroundColor: Colors.white,
				shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
				tapTargetSize: MaterialTapTargetSize.shrinkWrap,
			),
			onPressed: _salir,
			icon: const Icon(Icons.logout_rounded),
		);
		final textoCorreo = Text(
			email,
			style: const TextStyle(
				fontSize: 13,
				fontWeight: FontWeight.w600,
				color: AidaColors.textoPrincipal,
			),
			maxLines: 2,
			overflow: TextOverflow.ellipsis,
		);
		Widget marcaAida(double alto) {
			return Image.asset(
				AidaAssets.aida,
				height: alto,
				fit: BoxFit.contain,
			);
		}

		return LayoutBuilder(
			builder: (context, c) {
				final estrecho = c.maxWidth < 400;
				if (estrecho) {
					return Padding(
						padding: const EdgeInsets.fromLTRB(12, 6, 8, 10),
						child: Column(
							mainAxisSize: MainAxisSize.min,
							children: [
								Row(
									crossAxisAlignment: CrossAxisAlignment.center,
									children: [
										Expanded(child: textoCorreo),
										botonSalir,
									],
								),
								const SizedBox(height: 10),
								Center(child: marcaAida(40)),
							],
						),
					);
				}
				return Padding(
					padding: const EdgeInsets.fromLTRB(12, 10, 8, 14),
					child: Row(
						crossAxisAlignment: CrossAxisAlignment.center,
						children: [
							Expanded(
								flex: 2,
								child: Align(
									alignment: Alignment.centerLeft,
									child: textoCorreo,
								),
							),
							Expanded(
								flex: 3,
								child: Center(child: marcaAida(46)),
							),
							SizedBox(
								width: 40,
								child: Align(
									alignment: Alignment.centerRight,
									child: botonSalir,
								),
							),
						],
					),
				);
			},
		);
	}

	Widget _pestanaCabecera({
		required bool activa,
		required String texto,
		required VoidCallback onTap,
	}) {
		return Material(
			color: activa ? AidaColors.pestanaActiva : Colors.white,
			borderRadius: BorderRadius.circular(12),
			child: InkWell(
				borderRadius: BorderRadius.circular(12),
				onTap: onTap,
				child: Container(
					padding: const EdgeInsets.symmetric(vertical: 14),
					decoration: BoxDecoration(
						borderRadius: BorderRadius.circular(12),
						border: Border.all(color: activa ? AidaColors.botonGrisOscuro : AidaColors.borde, width: activa ? 0 : 1.2),
					),
					alignment: Alignment.center,
					child: Text(
						texto,
						style: TextStyle(
							fontWeight: FontWeight.w800,
							color: activa ? Colors.white : AidaColors.textoPrincipal,
						),
					),
				),
			),
		);
	}
}
