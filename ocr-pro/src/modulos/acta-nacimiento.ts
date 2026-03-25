import type { ReferenciaAlumnoPadron, ResultadoValidacionOcr } from "../tipos.js";
import { contieneNombreAproximado, normalizarParaComparar } from "../texto-utils.js";

export const METADATOS_ACTA = [
	"nombreCompleto",
	"fechaNacimiento",
	"folioActa",
	"nombrePadre",
	"nombreMadre",
] as const;

/** Patrones orientativos; sustituir por salida real del OCR. */
const RE_FECHA = /\b(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})\b/;
const RE_FOLIO = /folio[:\s]*([A-Z0-9\-]{4,})/i;
const RE_PADRE = /padre[:\s]*([^\n]+)/i;
const RE_MADRE = /madre[:\s]*([^\n]+)/i;

export function extraerMetadatosActa(textoPlano: string): Record<string, string | undefined> {
	const fecha = textoPlano.match(RE_FECHA)?.[1]?.trim();
	const folio = textoPlano.match(RE_FOLIO)?.[1]?.trim();
	const padre = textoPlano.match(RE_PADRE)?.[1]?.trim();
	const madre = textoPlano.match(RE_MADRE)?.[1]?.trim();
	const lineas = textoPlano.split(/\n/).map((l) => l.trim()).filter(Boolean);
	const nombreCompleto = lineas[0];

	return {
		nombreCompleto,
		fechaNacimiento: fecha,
		folioActa: folio,
		nombrePadre: padre,
		nombreMadre: madre,
	};
}

export function validarActaConPadron(
	textoPlano: string,
	alumno: ReferenciaAlumnoPadron,
): ResultadoValidacionOcr {
	const meta = extraerMetadatosActa(textoPlano);
	const nombreDoc = meta.nombreCompleto ?? textoPlano.slice(0, 400);
	const coincide = contieneNombreAproximado(nombreDoc, alumno.nombreCompletoNormalizado);

	return {
		seguroValidado: coincide && Boolean(meta.fechaNacimiento) && Boolean(meta.folioActa),
		mensajeAdvertencia: coincide
			? undefined
			: "El documento no parece ser el elegido; por favor reinténtalo.",
		metadatosExtraidos: Object.fromEntries(
			Object.entries(meta).map(([k, v]) => [k, v !== undefined ? normalizarParaComparar(v) : v]),
		),
	};
}
