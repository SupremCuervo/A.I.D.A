/**
 * Misma regla que aida-web: nombre técnico seguro para Storage.
 * {slug_alumno}_{slug_tipo}.{ext}
 */

export const TIPOS_DOCUMENTO = {
	acta_nacimiento: "acta_nacimiento",
	curp: "curp",
	ine_tutor: "ine_tutor",
	comprobante_domicilio: "comprobante_domicilio",
	certificado_medico: "certificado_medico",
} as const;

export type TipoDocumentoClave = keyof typeof TIPOS_DOCUMENTO;

const EXTENSIONES_PERMITIDAS = new Set(["pdf", "png", "jpg", "jpeg", "webp"]);

function quitarAcentos(texto: string): string {
	return texto.normalize("NFD").replace(/\p{M}/gu, "");
}

export function slugificar(texto: string): string {
	const sinAcentos = quitarAcentos(texto.trim().toLowerCase());
	const soloSeguro = sinAcentos.replace(/[^a-z0-9]+/g, "_");
	return soloSeguro.replace(/^_+|_+$/g, "").replace(/_+/g, "_") || "sin_nombre";
}

export function esTipoDocumentoValido(valor: string): valor is TipoDocumentoClave {
	return Object.prototype.hasOwnProperty.call(TIPOS_DOCUMENTO, valor);
}

export function nombreArchivoEstandar(
	nombreAlumno: string,
	tipoDocumento: TipoDocumentoClave,
	extension: string = "pdf",
): { nombreCompleto: string; slugAlumno: string; slugTipo: string; extension: string } {
	const ext = extension.replace(/^\./, "").toLowerCase();
	if (!EXTENSIONES_PERMITIDAS.has(ext)) {
		throw new Error(`Extensión no permitida: ${extension}`);
	}
	const slugAlumno = slugificar(nombreAlumno);
	const slugTipo = TIPOS_DOCUMENTO[tipoDocumento];
	const nombreCompleto = `${slugAlumno}_${slugTipo}.${ext}`;
	return { nombreCompleto, slugAlumno, slugTipo, extension: ext };
}
