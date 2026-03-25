import type { ReferenciaAlumnoPadron, ResultadoValidacionOcr } from "../tipos.js";
import { normalizarParaComparar } from "../texto-utils.js";

export const METADATOS_INE = ["nombreTutor", "claveElector", "vigencia"] as const;

const RE_CLAVE = /clave[:\s]*([A-Z0-9]{16,20})/i;
const RE_VIGENCIA = /vigencia[:\s]*(\d{4}\s*[-–]\s*\d{4}|\d{2}\/\d{4}\s*[-–]\s*\d{2}\/\d{4})/i;

export function extraerMetadatosIne(textoPlano: string): Record<string, string | undefined> {
	const clave = textoPlano.match(RE_CLAVE)?.[1]?.trim();
	const vigencia = textoPlano.match(RE_VIGENCIA)?.[1]?.trim();
	const lineas = textoPlano.split(/\n/).map((l) => l.trim()).filter(Boolean);
	return {
		nombreTutor: lineas[0],
		claveElector: clave,
		vigencia,
	};
}

export function validarIneConPadron(
	textoPlano: string,
	_alumno: ReferenciaAlumnoPadron,
): ResultadoValidacionOcr {
	const meta = extraerMetadatosIne(textoPlano);
	const ok = Boolean(meta.claveElector && meta.vigencia && meta.nombreTutor && meta.nombreTutor.length > 3);
	return {
		seguroValidado: ok,
		mensajeAdvertencia: ok
			? undefined
			: "El documento no parece ser el elegido; por favor reinténtalo.",
		metadatosExtraidos: {
			nombreTutor: meta.nombreTutor ? normalizarParaComparar(meta.nombreTutor) : undefined,
			claveElector: meta.claveElector,
			vigencia: meta.vigencia,
		},
	};
}
