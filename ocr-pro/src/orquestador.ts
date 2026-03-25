import { validarActaConPadron } from "./modulos/acta-nacimiento.js";
import { validarCertificadoConPadron } from "./modulos/certificado-medico.js";
import { validarComprobanteConPadron } from "./modulos/comprobante-domicilio.js";
import { validarCurpConPadron } from "./modulos/curp.js";
import { validarIneConPadron } from "./modulos/ine-tutor.js";
import type { ReferenciaAlumnoPadron, ResultadoValidacionOcr, TipoDocumentoClave } from "./tipos.js";
import { normalizarParaComparar } from "./texto-utils.js";

/**
 * Ejecuta únicamente el módulo del tipo seleccionado sobre el texto ya OCR.
 */
export function ejecutarValidacionFragmentada(
	textoPlanoOcr: string,
	tipo: TipoDocumentoClave,
	nombreCompletoAlumnoPadron: string,
): ResultadoValidacionOcr {
	const ref: ReferenciaAlumnoPadron = {
		nombreCompletoNormalizado: normalizarParaComparar(nombreCompletoAlumnoPadron),
	};

	switch (tipo) {
		case "acta_nacimiento":
			return validarActaConPadron(textoPlanoOcr, ref);
		case "curp":
			return validarCurpConPadron(textoPlanoOcr, ref);
		case "ine_tutor":
			return validarIneConPadron(textoPlanoOcr, ref);
		case "comprobante_domicilio":
			return validarComprobanteConPadron(textoPlanoOcr, ref);
		case "certificado_medico":
			return validarCertificadoConPadron(textoPlanoOcr, ref);
	}
}
