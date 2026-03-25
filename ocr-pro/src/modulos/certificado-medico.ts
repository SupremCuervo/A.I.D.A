import type { ReferenciaAlumnoPadron, ResultadoValidacionOcr } from "../tipos.js";
import { contieneNombreAproximado, normalizarParaComparar } from "../texto-utils.js";

export const METADATOS_CERTIFICADO = [
	"nombreAlumno",
	"fechaExpedicion",
	"cedulaProfesional",
] as const;

const RE_CED = /ced\.?\s*prof\.?[:\s]*(\d{6,10})/i;
const RE_FECHA = /\b(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})\b/;

export function extraerMetadatosCertificado(textoPlano: string): Record<string, string | undefined> {
	const ced = textoPlano.match(RE_CED)?.[1]?.trim();
	const fecha = textoPlano.match(RE_FECHA)?.[1]?.trim();
	return {
		nombreAlumno: undefined,
		fechaExpedicion: fecha,
		cedulaProfesional: ced,
	};
}

export function validarCertificadoConPadron(
	textoPlano: string,
	alumno: ReferenciaAlumnoPadron,
): ResultadoValidacionOcr {
	const meta = extraerMetadatosCertificado(textoPlano);
	const nombreOk = contieneNombreAproximado(textoPlano, alumno.nombreCompletoNormalizado);
	const ok = nombreOk && Boolean(meta.cedulaProfesional) && Boolean(meta.fechaExpedicion);

	return {
		seguroValidado: ok,
		mensajeAdvertencia: ok
			? undefined
			: "El documento no parece ser el elegido; por favor reinténtalo.",
		metadatosExtraidos: {
			nombreAlumno: nombreOk ? normalizarParaComparar(alumno.nombreCompletoNormalizado) : undefined,
			fechaExpedicion: meta.fechaExpedicion,
			cedulaProfesional: meta.cedulaProfesional,
		},
	};
}
