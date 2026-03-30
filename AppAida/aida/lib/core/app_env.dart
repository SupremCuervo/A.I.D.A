import "dart:io";

import "package:flutter_dotenv/flutter_dotenv.dart";

/// Supabase y OCR: por prioridad
/// 1) Variables de entorno del proceso (`Platform.environment`) — útil en Windows/macOS/Linux al ejecutar.
/// 2) `assets/env/app.env` (edítalo una vez; sin `--dart-define` en cada comando).
/// 3) `--dart-define=...` al compilar/ejecutar (CI o preferencia tuya).
///
/// En Android/iOS empaquetado, [Platform.environment] no trae el PATH de tu PC;
/// usa el archivo `.env` embebido o `dart-define`.
class AppEnv {
	AppEnv._();

	static String _v(String key) {
		final sys = Platform.environment[key];
		if (sys != null && sys.trim().isNotEmpty) {
			return sys.trim();
		}
		final dot = dotenv.env[key];
		if (dot != null && dot.trim().isNotEmpty) {
			return dot.trim();
		}
		switch (key) {
			case "SUPABASE_URL":
				return const String.fromEnvironment(
					"SUPABASE_URL",
					defaultValue: "",
				);
			case "SUPABASE_ANON_KEY":
				return const String.fromEnvironment(
					"SUPABASE_ANON_KEY",
					defaultValue: "",
				);
			case "AIDA_OCR_API_BASE":
				return const String.fromEnvironment(
					"AIDA_OCR_API_BASE",
					defaultValue: "",
				);
			default:
				return "";
		}
	}

	/// Igual que `NEXT_PUBLIC_SUPABASE_URL`.
	static String get supabaseUrl => _v("SUPABASE_URL");

	/// Igual que `NEXT_PUBLIC_SUPABASE_ANON_KEY` (nunca uses service_role en la app).
	static String get supabaseAnonKey => _v("SUPABASE_ANON_KEY");

	/// Igual que `AIDA_OCR_API_BASE_URL` en aida-web.
	static String get ocrApiBase => _v("AIDA_OCR_API_BASE");

	static bool get hasSupabase =>
		supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
