/**
 * Claves alineadas con aida-web `TIPOS_DOCUMENTO`.
 */
export const TIPOS_DOCUMENTO = {
	acta_nacimiento: "acta_nacimiento",
	curp: "curp",
	ine_tutor: "ine_tutor",
	comprobante_domicilio: "comprobante_domicilio",
	certificado_medico: "certificado_medico",
} as const;

export type TipoDocumentoClave = keyof typeof TIPOS_DOCUMENTO;

export type ReferenciaAlumnoPadron = {
	nombreCompletoNormalizado: string;
};

export type ResultadoValidacionOcr = {
	/** true solo si coincidencia segura con padrón / reglas del tipo. */
	seguroValidado: boolean;
	mensajeAdvertencia?: string;
	metadatosExtraidos: Record<string, string | undefined>;
};
