import type { ReferenciaAlumnoPadron, ResultadoValidacionOcr } from "../tipos.js";
import { contieneNombreAproximado, normalizarParaComparar } from "../texto-utils.js";

export const METADATOS_CURP = ["claveCurp", "nombreEnDocumento", "entidadFederativa"] as const;

const RE_CURP = /\b([A-Z]{4}\d{6}[HM][A-Z]{5}[A-Z0-9]\d)\b/i;

export function extraerMetadatosCurp(textoPlano: string): Record<string, string | undefined> {
	const curp = textoPlano.match(RE_CURP)?.[1]?.toUpperCase();
	const entidad = curp?.substring(11, 13);
	return {
		claveCurp: curp,
		nombreEnDocumento: undefined,
		entidadFederativa: entidad,
	};
}

export function validarCurpConPadron(
	textoPlano: string,
	alumno: ReferenciaAlumnoPadron,
): ResultadoValidacionOcr {
	const meta = extraerMetadatosCurp(textoPlano);
	const tieneCurp = Boolean(meta.claveCurp && meta.claveCurp.length === 18);
	const nombreEnTexto = contieneNombreAproximado(textoPlano, alumno.nombreCompletoNormalizado);

	return {
		seguroValidado: tieneCurp && nombreEnTexto,
		mensajeAdvertencia:
			tieneCurp && nombreEnTexto
				? undefined
				: "El documento no parece ser el elegido; por favor reinténtalo.",
		metadatosExtraidos: {
			claveCurp: meta.claveCurp,
			entidadFederativa: meta.entidadFederativa,
			nombreEnDocumento: nombreEnTexto ? normalizarParaComparar(alumno.nombreCompletoNormalizado) : undefined,
		},
	};
}
