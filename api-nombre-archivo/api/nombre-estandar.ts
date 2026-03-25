import type { VercelRequest, VercelResponse } from "@vercel/node";
import {
	esTipoDocumentoValido,
	nombreArchivoEstandar,
	TIPOS_DOCUMENTO,
} from "../lib/nombre-archivo";

function cors(res: VercelResponse): void {
	res.setHeader("Access-Control-Allow-Origin", "*");
	res.setHeader("Access-Control-Allow-Methods", "POST, OPTIONS");
	res.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
}

type Cuerpo = {
	nombreAlumno?: string;
	tipoDocumento?: string;
	extension?: string;
};

export default async function handler(req: VercelRequest, res: VercelResponse): Promise<void> {
	cors(res);
	if (req.method === "OPTIONS") {
		res.status(204).end();
		return;
	}
	if (req.method !== "POST") {
		res.status(405).json({ error: "Método no permitido" });
		return;
	}

	let cuerpo: Cuerpo;
	try {
		cuerpo = typeof req.body === "string" ? (JSON.parse(req.body) as Cuerpo) : (req.body as Cuerpo);
	} catch {
		res.status(400).json({ error: "JSON inválido" });
		return;
	}

	const nombreAlumno = typeof cuerpo.nombreAlumno === "string" ? cuerpo.nombreAlumno : "";
	const tipoDocumento = typeof cuerpo.tipoDocumento === "string" ? cuerpo.tipoDocumento : "";
	const extension = typeof cuerpo.extension === "string" ? cuerpo.extension : "pdf";

	if (!nombreAlumno.trim()) {
		res.status(400).json({ error: "nombreAlumno es obligatorio" });
		return;
	}
	if (!esTipoDocumentoValido(tipoDocumento)) {
		res.status(400).json({
			error: "tipoDocumento no válido",
			tiposPermitidos: Object.keys(TIPOS_DOCUMENTO),
		});
		return;
	}

	try {
		const r = nombreArchivoEstandar(nombreAlumno, tipoDocumento, extension);
		res.status(200).json({
			nombreTecnico: r.nombreCompleto,
			slugAlumno: r.slugAlumno,
			slugTipo: r.slugTipo,
			extension: r.extension,
		});
	} catch (e) {
		const msg = e instanceof Error ? e.message : "Error";
		res.status(400).json({ error: msg });
	}
}
