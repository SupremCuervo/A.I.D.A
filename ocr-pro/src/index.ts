export {
	TIPOS_DOCUMENTO,
	type ReferenciaAlumnoPadron,
	type ResultadoValidacionOcr,
	type TipoDocumentoClave,
} from "./tipos.js";
export { ejecutarValidacionFragmentada } from "./orquestador.js";
export { normalizarParaComparar, contieneNombreAproximado } from "./texto-utils.js";
export { extraerMetadatosActa, METADATOS_ACTA } from "./modulos/acta-nacimiento.js";
export { extraerMetadatosCurp, METADATOS_CURP } from "./modulos/curp.js";
export { extraerMetadatosIne, METADATOS_INE } from "./modulos/ine-tutor.js";
export {
	extraerMetadatosComprobante,
	METADATOS_COMPROBANTE,
} from "./modulos/comprobante-domicilio.js";
export {
	extraerMetadatosCertificado,
	METADATOS_CERTIFICADO,
} from "./modulos/certificado-medico.js";
