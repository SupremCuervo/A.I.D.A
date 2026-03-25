import type { ReferenciaAlumnoPadron, ResultadoValidacionOcr } from "../tipos.js";
import { normalizarParaComparar } from "../texto-utils.js";

export const METADATOS_COMPROBANTE = ["fechaEmision", "direccionCompleta", "nombreTitular"] as const;

const RE_FECHA = /\b(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})\b/;
const RE_CP = /\b\d{5}\b/;

export function extraerMetadatosComprobante(textoPlano: string): Record<string, string | undefined> {
	const fecha = textoPlano.match(RE_FECHA)?.[1];
	const cp = textoPlano.match(RE_CP)?.[0];
	const lineas = textoPlano.split(/\n/).map((l) => l.trim()).filter(Boolean);
	return {
		fechaEmision: fecha,
		direccionCompleta: cp ? lineas.join(" ").slice(0, 200) : lineas.join(" ").slice(0, 200),
		nombreTitular: lineas[0],
	};
}

export function validarComprobanteConPadron(
	textoPlano: string,
	_alumno: ReferenciaAlumnoPadron,
): ResultadoValidacionOcr {
	const meta = extraerMetadatosComprobante(textoPlano);
	const ok = Boolean(meta.fechaEmision && (meta.direccionCompleta?.length ?? 0) > 10);
	return {
		seguroValidado: ok,
		mensajeAdvertencia: ok
			? undefined
			: "El documento no parece ser el elegido; por favor reinténtalo.",
		metadatosExtraidos: {
			fechaEmision: meta.fechaEmision,
			direccionCompleta: meta.direccionCompleta
				? normalizarParaComparar(meta.direccionCompleta)
				: undefined,
			nombreTitular: meta.nombreTitular
				? normalizarParaComparar(meta.nombreTitular)
				: undefined,
		},
	};
}
