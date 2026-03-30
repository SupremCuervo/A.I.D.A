import "dart:typed_data";

import "package:dio/dio.dart";

/// Cliente directo al servicio API-OCR (misma forma que el proxy `/api/orientador/ocr/*` de aida-web).
/// Referencia de rutas: `/ocr/prepare` y `/ocr/extract` (multipart).
class AidaOcrClient {
	AidaOcrClient(String base)
		: _root = _sinBarrasFinales(base.trim());

	final String _root;

	static String _sinBarrasFinales(String u) {
		var s = u.trim();
		while (s.endsWith("/")) {
			s = s.substring(0, s.length - 1);
		}
		return s;
	}

	bool get isConfigured => _root.isNotEmpty;

	Dio get _dio => Dio(
		BaseOptions(
			baseUrl: _root,
			connectTimeout: const Duration(seconds: 90),
			receiveTimeout: const Duration(seconds: 90),
			sendTimeout: const Duration(seconds: 90),
		),
	);

	/// Mejora la imagen (binarización / pipeline del API). Si no hay OCR o falla, devuelve el JPEG original.
	///
	/// [corregirPerspectiva]: en cámara normal conviene `true`; si la imagen ya viene recortada enderezada
	/// (p. ej. escáner nativo tipo CamScanner), usa `false` para no pasar dos veces por corrección.
	Future<Uint8List> prepare(
		Uint8List jpegOriginal, {
		required bool esPlantilla,
		bool corregirPerspectiva = true,
	}) async {
		if (!isConfigured) {
			return jpegOriginal;
		}
		try {
			final form = FormData.fromMap({
				"file": MultipartFile.fromBytes(jpegOriginal, filename: "captura.jpg"),
				"binarizar": esPlantilla ? "false" : "true",
				"corregir_perspectiva": corregirPerspectiva ? "true" : "false",
			});
			final res = await _dio.post<List<int>>(
				"/ocr/prepare",
				data: form,
				options: Options(responseType: ResponseType.bytes),
			);
			if (res.statusCode == 200 && res.data != null && res.data!.isNotEmpty) {
				return Uint8List.fromList(res.data!);
			}
		} on DioException {
			/* red / timeout / TLS */
		} catch (_) {
			/* respuesta no válida */
		}
		return jpegOriginal;
	}

	/// Extrae campos según [tramite] (curp, ine, …). Devuelve el JSON decodificado o null.
	Future<Map<String, dynamic>?> extract({
		required Uint8List primeraPaginaJpeg,
		required String tramite,
	}) async {
		if (!isConfigured) {
			return null;
		}
		try {
			final form = FormData.fromMap({
				"file": MultipartFile.fromBytes(primeraPaginaJpeg, filename: "pagina1.jpg"),
				"tramite": tramite,
				"lang": "spa",
				"use_ocr_space_fallback": "true",
			});
			final res = await _dio.post<Map<String, dynamic>>(
				"/ocr/extract",
				data: form,
				options: Options(responseType: ResponseType.json),
			);
			if (res.statusCode != null && res.statusCode! >= 200 && res.statusCode! < 300) {
				return res.data;
			}
		} on DioException {
			rethrow;
		} catch (_) {
			return null;
		}
		return null;
	}
}
