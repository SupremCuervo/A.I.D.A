/** Normaliza para comparar con padrón: minúsculas, sin acentos, espacios colapsados. */
export function normalizarParaComparar(texto: string): string {
	return texto
		.normalize("NFD")
		.replace(/\p{M}/gu, "")
		.toLowerCase()
		.replace(/\s+/g, " ")
		.trim();
}

export function contieneNombreAproximado(haystack: string, nombreAlumno: string): boolean {
	const h = normalizarParaComparar(haystack);
	const n = normalizarParaComparar(nombreAlumno);
	if (!n.length) {
		return false;
	}
	return h.includes(n);
}
