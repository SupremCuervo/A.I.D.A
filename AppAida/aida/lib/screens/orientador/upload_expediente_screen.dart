import "dart:typed_data";

import "package:dio/dio.dart";
import "package:flutter/material.dart";

import "../../services/ocr/aida_ocr_client.dart";
import "../../services/orientador_api.dart";
import "../../theme/aida_theme.dart";

const _tramitesOcr = <Map<String, String>>[
	{"value": "curp", "etiqueta": "CURP"},
	{"value": "ine", "etiqueta": "INE"},
	{"value": "acta_nacimiento", "etiqueta": "Acta de nacimiento"},
	{"value": "comprobante", "etiqueta": "Comprobante de domicilio"},
	{"value": "certificado_medico", "etiqueta": "Certificado médico"},
];

class UploadExpedienteScreen extends StatefulWidget {
	const UploadExpedienteScreen({
		super.key,
		required this.orientadorApi,
		required this.ocrClient,
		required this.pdfBytes,
		required this.nombreArchivo,
		required this.primeraPaginaJpeg,
		this.cuentaIdPreseleccionado,
		this.padronIdPreseleccionado,
		this.ocrPrecarga,
		this.ocrPrecargaError,
	});

	final OrientadorApi orientadorApi;
	final AidaOcrClient ocrClient;
	final Uint8List pdfBytes;
	final String nombreArchivo;
	final Uint8List primeraPaginaJpeg;
	final String? cuentaIdPreseleccionado;
	final String? padronIdPreseleccionado;
	/// Resultado de `/ocr/extract` ya ejecutado en la pantalla anterior (p. ej. al crear el PDF).
	final Map<String, dynamic>? ocrPrecarga;
	final String? ocrPrecargaError;

	@override
	State<UploadExpedienteScreen> createState() => _UploadExpedienteScreenState();
}

class _UploadExpedienteScreenState extends State<UploadExpedienteScreen> {
	final _buscarCtrl = TextEditingController();
	final _gradoCtrl = TextEditingController();
	final _matriculaCtrl = TextEditingController();
	final Map<String, TextEditingController> _ocrFieldCtrls = {};

	String _tramite = "curp";
	String? _padronSel;
	String? _grupoDestinoId;
	String? _carreraId;

	List<AlumnoExpedienteLista> _alumnos = [];
	List<GrupoCat> _grupos = [];
	List<CarreraCat> _carreras = [];
	bool _cargandoCat = true;
	bool _extrayendo = false;
	bool _subiendo = false;
	bool _extraerConOcr = true;
	String? _ocrError;
	Map<String, dynamic>? _ocrFields;
	String? _error;

	@override
	void initState() {
		super.initState();
		if (widget.padronIdPreseleccionado != null) {
			_padronSel = widget.padronIdPreseleccionado;
		}
		if (!widget.ocrClient.isConfigured) {
			_extraerConOcr = false;
		}
		if (widget.ocrPrecarga != null) {
			_aplicarRespuestaOcrExitosa(widget.ocrPrecarga!);
			_ocrError = null;
		} else if (widget.ocrPrecargaError != null && widget.ocrPrecargaError!.trim().isNotEmpty) {
			_ocrError = widget.ocrPrecargaError!.trim();
		}
		_cargarCatalogos();
		if (widget.ocrPrecarga == null &&
			(widget.ocrPrecargaError == null || widget.ocrPrecargaError!.trim().isEmpty) &&
			_extraerConOcr) {
			_ejecutarExtract();
		}
	}

	@override
	void dispose() {
		_liberarControladoresOcr();
		_buscarCtrl.dispose();
		_gradoCtrl.dispose();
		_matriculaCtrl.dispose();
		super.dispose();
	}

	void _liberarControladoresOcr() {
		for (final c in _ocrFieldCtrls.values) {
			c.dispose();
		}
		_ocrFieldCtrls.clear();
	}

	void _reconstruirControladoresOcr(Map<String, dynamic> fields) {
		_liberarControladoresOcr();
		for (final e in fields.entries) {
			_ocrFieldCtrls[e.key] = TextEditingController(text: _textoInicialValorOcr(e.value));
		}
	}

	static String _textoInicialValorOcr(dynamic v) {
		if (v is Map && v["value"] != null) {
			return "${v["value"]}".trim();
		}
		if (v is String) {
			return v.trim();
		}
		return "";
	}

	void _volcarOcrEditadoABusqueda() {
		for (final k in const [
			"nombre",
			"nombre_completo",
			"nombres",
			"nombre_alumno",
			"nombre_tutor",
			"nombre_titular",
		]) {
			final c = _ocrFieldCtrls[k];
			if (c != null) {
				final t = c.text.trim();
				if (t.isNotEmpty) {
					_buscarCtrl.text = t;
					break;
				}
			}
		}
		for (final k in const ["matricula", "numero_control", "no_control"]) {
			final c = _ocrFieldCtrls[k];
			if (c != null) {
				final t = c.text.trim();
				if (t.isNotEmpty) {
					_matriculaCtrl.text = t;
					break;
				}
			}
		}
	}

	void _mostrarVistaPreviaAmpliada() {
		showDialog<void>(
			context: context,
			builder: (ctx) => Dialog(
				insetPadding: const EdgeInsets.all(16),
				child: Column(
					mainAxisSize: MainAxisSize.min,
					children: [
						Padding(
							padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
							child: Row(
								children: [
									const Expanded(
										child: Text(
											"Vista previa — pellizca para zoom",
											style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
										),
									),
									IconButton(
										onPressed: () => Navigator.pop(ctx),
										icon: const Icon(Icons.close_rounded),
									),
								],
							),
						),
						SizedBox(
							height: MediaQuery.sizeOf(ctx).height * 0.72,
							width: double.maxFinite,
							child: InteractiveViewer(
								minScale: 0.4,
								maxScale: 4,
								child: Image.memory(
									widget.primeraPaginaJpeg,
									fit: BoxFit.contain,
								),
							),
						),
					],
				),
			),
		);
	}

	Future<void> _cargarCatalogos() async {
		setState(() => _cargandoCat = true);
		try {
			final api = widget.orientadorApi;
			final bundle = await api.expedienteListar();
			final gr = await api.gruposCatalogo();
			if (!mounted) {
				return;
			}
			setState(() {
				_alumnos = bundle.alumnos;
				_grupos = gr.where((g) => g.idDestino().isNotEmpty).toList();
				_carreras = bundle.carreras;
				_cargandoCat = false;
			});
			_syncPreseleccion();
		} catch (e) {
			if (mounted) {
				setState(() {
					_cargandoCat = false;
					_error = e.toString();
				});
			}
		}
	}

	void _syncPreseleccion() {
		final cid = widget.cuentaIdPreseleccionado;
		if (cid == null) {
			return;
		}
		for (final a in _alumnos) {
			if (a.cuentaId == cid) {
				_padronSel = a.padronId;
				_aplicarAlumno(a);
				_buscarCtrl.text = a.nombreCompleto;
				setState(() {});
				return;
			}
		}
	}

	List<AlumnoExpedienteLista> get _filtrados {
		final conCuenta = _alumnos.where((a) => a.cuentaId != null && a.cuentaId!.trim().isNotEmpty).toList();
		final q = _buscarCtrl.text.trim().toLowerCase();
		if (q.isEmpty) {
			return conCuenta;
		}
		return conCuenta.where((a) => a.nombreCompleto.toLowerCase().contains(q)).toList();
	}

	AlumnoExpedienteLista? get _alumnoElegido {
		final id = _padronSel;
		if (id == null) {
			return null;
		}
		for (final a in _filtrados) {
			if (a.padronId == id) {
				return a;
			}
		}
		return null;
	}

	void _aplicarAlumno(AlumnoExpedienteLista a) {
		_matriculaCtrl.text = a.matricula;
		_gradoCtrl.text = a.grado;
		final gid = a.grupoTokenId != null && a.grupoTokenId!.trim().isNotEmpty
			? a.grupoTokenId!
			: (a.institucionGrupoId != null && a.institucionGrupoId!.trim().isNotEmpty
					? a.institucionGrupoId!
					: "");
		_grupoDestinoId = gid.isEmpty ? null : gid;
		_carreraId = (a.carreraId != null && a.carreraId!.trim().isNotEmpty) ? a.carreraId : null;
	}

	void _aplicarRespuestaOcrExitosa(Map<String, dynamic> data) {
		_ocrFields = data;
		final raw = data["fields"];
		final fields = raw is Map ? Map<String, dynamic>.from(Map<dynamic, dynamic>.from(raw)) : <String, dynamic>{};
		data["fields"] = fields;
		_reconstruirControladoresOcr(fields);
		final nombreOcr = _valorCampo(fields, const [
			"nombre",
			"nombre_tutor",
			"nombre_titular",
			"nombre_alumno",
			"nombre_completo",
			"nombres",
		]);
		if (nombreOcr.isNotEmpty) {
			_buscarCtrl.text = nombreOcr;
		}
		final mat = _valorCampo(fields, const ["matricula", "numero_control", "no_control"]);
		if (mat.isNotEmpty) {
			_matriculaCtrl.text = mat;
		}
	}

	Future<void> _ejecutarExtract() async {
		if (!_extraerConOcr) {
			return;
		}
		_liberarControladoresOcr();
		setState(() {
			_extrayendo = true;
			_ocrError = null;
			_ocrFields = null;
		});
		try {
			if (!widget.ocrClient.isConfigured) {
				if (mounted) {
					setState(() => _ocrError = "OCR no configurado. Usa --dart-define=AIDA_OCR_API_BASE=…");
				}
				return;
			}
			final data = await widget.ocrClient.extract(
				primeraPaginaJpeg: widget.primeraPaginaJpeg,
				tramite: _tramite,
			);
			if (!mounted) {
				return;
			}
			if (data == null) {
				setState(
					() => _ocrError =
						"Sin respuesta del OCR. Revisa AIDA_OCR_API_BASE, red y que /ocr/extract esté disponible. Puedes continuar y rellenar a mano.",
				);
				return;
			}
			final rawFields = data["fields"];
			final hayMapaCampos = rawFields is Map;
			final explicitoFallo = data["success"] == false || data["success"] == 0;
			final exitoDeclarado = data["success"] == true || data["success"] == 1;
			if (!hayMapaCampos) {
				if (explicitoFallo || !exitoDeclarado) {
					final hint = data["error"]?.toString() ?? data["message"]?.toString() ?? "";
					setState(() {
						_ocrError = hint.isNotEmpty
							? "OCR: $hint · Puedes rellenar a mano y subir igual."
							: "Sin campos en la respuesta del OCR. Puedes rellenar a mano y subir igual.";
					});
					return;
				}
				final copia = Map<String, dynamic>.from(data);
				copia["fields"] = <String, dynamic>{};
				setState(() => _aplicarRespuestaOcrExitosa(copia));
				return;
			}
			final fm = Map<String, dynamic>.from(Map<dynamic, dynamic>.from(rawFields));
			data["fields"] = fm;
			if (explicitoFallo && fm.isEmpty) {
				final hint = data["error"]?.toString() ?? data["message"]?.toString() ?? "";
				setState(() {
					_ocrError = hint.isNotEmpty
						? "OCR: $hint · Puedes editar o dejar vacío y subir si ya elegiste al alumno."
						: "OCR sin datos. Puedes completar a mano y subir igual.";
					_aplicarRespuestaOcrExitosa(data);
				});
				return;
			}
			setState(() => _aplicarRespuestaOcrExitosa(data));
		} on DioException catch (e) {
			if (mounted) {
				setState(
					() => _ocrError =
						"Red OCR: ${e.message ?? e.type.name}. Comprueba VPN, firewall y la URL del servicio. Puedes continuar sin autocompletado.",
				);
			}
		} catch (e) {
			if (mounted) {
				setState(() => _ocrError = "Error al extraer datos: $e");
			}
		} finally {
			if (mounted) {
				setState(() => _extrayendo = false);
			}
		}
	}

	static String _valorCampo(Map<String, dynamic> fields, List<String> claves) {
		for (final k in claves) {
			final o = fields[k];
			if (o is Map && o["value"] is String) {
				final v = (o["value"] as String).trim();
				if (v.isNotEmpty) {
					return v;
				}
			}
			if (o is String && o.trim().isNotEmpty) {
				return o.trim();
			}
		}
		return "";
	}

	Future<void> _agregar() async {
		_volcarOcrEditadoABusqueda();
		setState(() {});
		final a = _alumnoElegido;
		setState(() => _error = null);
		if (a?.cuentaId == null || a!.cuentaId!.isEmpty) {
			setState(() => _error = "Selecciona un alumno con cuenta (debe haber iniciado sesión al menos una vez).");
			return;
		}
		setState(() => _subiendo = true);
		try {
			final api = widget.orientadorApi;
			final destino = (_grupoDestinoId ?? "").trim();
			final patch = <String, dynamic>{};
			if (_matriculaCtrl.text.trim() != a.matricula.trim()) {
				patch["matricula"] = _matriculaCtrl.text.trim().isEmpty ? null : _matriculaCtrl.text.trim();
			}
			if (_gradoCtrl.text.trim() != a.grado.trim()) {
				patch["gradoAlumno"] = _gradoCtrl.text.trim().isEmpty ? null : _gradoCtrl.text.trim();
			}
			final carreraTrim = (_carreraId ?? "").trim();
			final carreraActual = (a.carreraId ?? "").trim();
			if (carreraTrim != carreraActual) {
				patch["carreraId"] = carreraTrim.isEmpty ? null : carreraTrim;
			}
			final gidActual = a.grupoTokenId != null && a.grupoTokenId!.trim().isNotEmpty
				? a.grupoTokenId!
				: (a.institucionGrupoId ?? "");
			if (destino.isNotEmpty && destino != gidActual) {
				patch["grupoTokenIdDestino"] = destino;
			}
			if (patch.isNotEmpty) {
				await api.patchPadron(a.padronId, patch);
			}
			var etiqueta = widget.nombreArchivo.replaceAll(RegExp(r"\.pdf\$", caseSensitive: false), "").trim();
			if (etiqueta.length > 80) {
				etiqueta = etiqueta.substring(0, 80);
			}
			if (etiqueta.isEmpty) {
				etiqueta = "Documento escaneado";
			}
			await api.subirAdjunto(
				cuentaId: a.cuentaId!,
				etiqueta: etiqueta,
				pdfBytes: widget.pdfBytes,
				nombreArchivo: widget.nombreArchivo,
			);
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Archivo agregado al expediente.")));
				Navigator.pop(context);
			}
		} catch (e) {
			setState(() => _error = e.toString());
		} finally {
			if (mounted) {
				setState(() => _subiendo = false);
			}
		}
	}

	@override
	Widget build(BuildContext context) {
		final lista = _filtrados.take(500).toList();
		final idsLista = lista.map((a) => a.padronId).toSet();
		final valorAlumno = _padronSel != null && idsLista.contains(_padronSel) ? _padronSel : null;

		return Scaffold(
			appBar: AppBar(
				title: const Text("Agregar Archivo a Expediente", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
			),
			body: SingleChildScrollView(
				padding: const EdgeInsets.all(16),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.stretch,
					children: [
						Text(
							widget.nombreArchivo,
							textAlign: TextAlign.center,
							style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
						),
						const SizedBox(height: 6),
						const Text(
							"Vista previa (1.ª página del PDF)",
							textAlign: TextAlign.center,
							style: TextStyle(color: AidaColors.textoSecundario, fontSize: 12),
						),
						const SizedBox(height: 8),
						Material(
							color: Colors.black12,
							borderRadius: BorderRadius.circular(12),
							child: InkWell(
								onTap: _mostrarVistaPreviaAmpliada,
								borderRadius: BorderRadius.circular(12),
								child: Container(
									height: 220,
									decoration: BoxDecoration(
										border: Border.all(color: AidaColors.borde),
										borderRadius: BorderRadius.circular(12),
									),
									clipBehavior: Clip.antiAlias,
									alignment: Alignment.center,
									child: Stack(
										alignment: Alignment.bottomCenter,
										children: [
											Image.memory(
												widget.primeraPaginaJpeg,
												fit: BoxFit.contain,
											),
											Container(
												width: double.infinity,
												padding: const EdgeInsets.symmetric(vertical: 6),
												color: Colors.black54,
												child: const Text(
													"Toca para ampliar y hacer zoom",
													textAlign: TextAlign.center,
													style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
												),
											),
										],
									),
								),
							),
						),
						const SizedBox(height: 16),
						SwitchListTile(
							contentPadding: EdgeInsets.zero,
							title: const Text(
								"Extraer datos con OCR",
								style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
							),
							subtitle: Text(
								widget.ocrClient.isConfigured
									? "Si lo desactivas, elige al alumno y edita grado, grupo, matrícula y carrera a mano; el archivo se sube a esa persona."
									: "Configura AIDA_OCR_API_BASE para usar extracción automática.",
								style: const TextStyle(fontSize: 11, height: 1.25),
							),
							value: widget.ocrClient.isConfigured && _extraerConOcr,
							onChanged: widget.ocrClient.isConfigured
								? (v) {
										if (!v) {
											_liberarControladoresOcr();
										}
										setState(() {
											_extraerConOcr = v;
											if (!v) {
												_extrayendo = false;
												_ocrFields = null;
												_ocrError = null;
											} else {
												_ejecutarExtract();
											}
										});
									}
								: null,
						),
						DropdownButtonFormField<String>(
							value: _tramite,
							decoration: const InputDecoration(labelText: "Tipo de documento (OCR)"),
							items: _tramitesOcr
								.map(
									(t) => DropdownMenuItem(
										value: t["value"],
										child: Text(t["etiqueta"]!),
									),
								)
								.toList(),
							onChanged: !_extraerConOcr || _extrayendo
								? null
								: (v) {
										if (v == null) {
											return;
										}
										setState(() => _tramite = v);
										_ejecutarExtract();
									},
						),
						if (_extraerConOcr && _extrayendo)
							const Padding(
								padding: EdgeInsets.only(top: 8),
								child: Text("Extrayendo datos…", style: TextStyle(fontSize: 12)),
							),
						if (_extraerConOcr && _ocrError != null)
							Padding(
								padding: const EdgeInsets.only(top: 6),
								child: Text(_ocrError!, style: const TextStyle(color: Colors.orange, fontSize: 12)),
							),
						if (_extraerConOcr && _ocrFields != null && _ocrFields!["fields"] != null)
							_panelOcr(_ocrFields!["fields"] as Map<String, dynamic>),
						if (widget.ocrClient.isConfigured) ...[
							const SizedBox(height: 12),
							OutlinedButton.icon(
								onPressed: _extrayendo
									? null
									: () {
											setState(() {
												if (!_extraerConOcr) {
													_extraerConOcr = true;
												}
											});
											_ejecutarExtract();
										},
								icon: _extrayendo
									? const SizedBox(
											width: 20,
											height: 20,
											child: CircularProgressIndicator(strokeWidth: 2),
										)
									: const Icon(Icons.document_scanner_outlined, size: 22),
								label: Text(
									_extrayendo ? "Escaneando documento…" : "Buscar otra vez y escanear el documento",
									textAlign: TextAlign.center,
								),
								style: OutlinedButton.styleFrom(
									foregroundColor: AidaColors.violeta700,
									side: const BorderSide(color: Color(0xFF7C3AED), width: 1.4),
									padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
								),
							),
							const SizedBox(height: 6),
							const Text(
								"Vuelve a leer la 1.ª página con el tipo de documento seleccionado y actualiza los datos detectados (nombre, matrícula y campos del OCR).",
								style: TextStyle(fontSize: 11, height: 1.3, color: AidaColors.textoSecundario),
							),
						],
						const SizedBox(height: 12),
						TextField(
							controller: _buscarCtrl,
							decoration: const InputDecoration(labelText: "Buscar nombre (alumno con cuenta)"),
							onChanged: (_) => setState(() {}),
						),
						const SizedBox(height: 8),
						DropdownButtonFormField<String>(
							value: valorAlumno,
							decoration: InputDecoration(labelText: "Alumno", hintText: _cargandoCat ? "Cargando…" : null),
							items: lista
								.map(
									(a) => DropdownMenuItem(
										value: a.padronId,
										child: Text("${a.nombreCompleto} · Grupo ${a.grupo}", overflow: TextOverflow.ellipsis),
									),
								)
								.toList(),
							onChanged: _cargandoCat
								? null
								: (v) {
										setState(() {
											_padronSel = v;
											final al = _alumnoPorPadron(v);
											if (al != null) {
												_aplicarAlumno(al);
											}
										});
									},
						),
						if (_filtrados.length > 500)
							const Text("Hay más de 500 coincidencias; acota con la búsqueda.", style: TextStyle(fontSize: 11, color: Colors.orange)),
						const SizedBox(height: 12),
						TextField(
							controller: _gradoCtrl,
							decoration: const InputDecoration(labelText: "Grado"),
						),
						const SizedBox(height: 8),
						DropdownButtonFormField<String>(
							value: _grupoDestinoId != null && _grupoDestinoId!.isNotEmpty ? _grupoDestinoId : null,
							decoration: const InputDecoration(labelText: "Grupo"),
							items: _grupos
								.map(
									(g) => DropdownMenuItem(
										value: g.idDestino(),
										child: Text(
											g.grupo.trim().isNotEmpty ? g.grupo.trim() : g.idDestino(),
											overflow: TextOverflow.ellipsis,
										),
									),
								)
								.toList(),
							onChanged: (v) => setState(() => _grupoDestinoId = v),
						),
						const SizedBox(height: 8),
						TextField(
							controller: _matriculaCtrl,
							decoration: const InputDecoration(labelText: "Matrícula"),
						),
						const SizedBox(height: 8),
						DropdownButtonFormField<String>(
							value: _carreraId != null && _carreraId!.isNotEmpty ? _carreraId : null,
							decoration: const InputDecoration(labelText: "Carrera"),
							items: _carreras.map((c) => DropdownMenuItem(value: c.id, child: Text(c.nombre))).toList(),
							onChanged: (v) => setState(() => _carreraId = v),
						),
						const SizedBox(height: 16),
						if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(color: Colors.red))),
						const SizedBox(height: 16),
						FilledButton.icon(
							onPressed: _subiendo ? null : _agregar,
							style: FilledButton.styleFrom(backgroundColor: AidaColors.botonGrisOscuro),
							icon: _subiendo
								? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
								: const Icon(Icons.upload_rounded),
							label: Text(_subiendo ? "Subiendo…" : "Agregar al expediente"),
						),
					],
				),
			),
		);
	}

	AlumnoExpedienteLista? _alumnoPorPadron(String? padronId) {
		if (padronId == null) {
			return null;
		}
		for (final a in _alumnos) {
			if (a.padronId == padronId) {
				return a;
			}
		}
		return null;
	}

	Widget _panelOcr(Map<String, dynamic> fields) {
		final keys = fields.keys.toList()..sort();
		return Container(
			margin: const EdgeInsets.only(top: 8),
			padding: const EdgeInsets.all(12),
			decoration: BoxDecoration(
				color: const Color(0xFFF5F3FF),
				borderRadius: BorderRadius.circular(12),
				border: Border.all(color: const Color(0xFFC4B5FD)),
			),
			child: Column(
				crossAxisAlignment: CrossAxisAlignment.start,
				children: [
					const Text(
						"Datos detectados (OCR)",
						style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF5B21B6)),
					),
					const SizedBox(height: 4),
					const Text(
						"Puedes corregir los valores. Si quedan vacíos, puedes subir igual con el alumno ya elegido.",
						style: TextStyle(fontSize: 10, height: 1.25, color: Color(0xFF6D28D9)),
					),
					const SizedBox(height: 10),
					if (keys.isEmpty)
						const Text(
							"Sin campos en esta respuesta. Elige alumno y sube cuando quieras.",
							style: TextStyle(fontSize: 12, color: Color(0xFF5B21B6)),
						)
					else
						...keys.map((key) {
							final c = _ocrFieldCtrls[key];
							if (c == null) {
								return const SizedBox.shrink();
							}
							return Padding(
								padding: const EdgeInsets.only(bottom: 10),
								child: TextField(
									controller: c,
									decoration: InputDecoration(
										labelText: key.replaceAll("_", " "),
										isDense: true,
										border: const OutlineInputBorder(),
										filled: true,
										fillColor: Colors.white,
									),
									style: const TextStyle(fontSize: 14),
									maxLines: null,
									keyboardType: TextInputType.multiline,
									minLines: 1,
								),
							);
						}),
				],
			),
		);
	}
}
