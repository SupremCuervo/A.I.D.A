# api-nombre-archivo

API mínima para **estandarizar nombres de archivo** antes de subir a Supabase Storage:

1. Entrada: nombre legible del alumno (con acentos y espacios) + tipo de documento + extensión.
2. Salida: nombre técnico `slug_alumno_slug_tipo.ext` sin caracteres problemáticos.

## Despliegue en Vercel

1. Crea un proyecto en [Vercel](https://vercel.com) enlazado a este repositorio/carpeta.
2. Raíz del proyecto: carpeta `api-nombre-archivo` (o monorepo con “Root Directory” apuntando aquí).
3. `npm install` y deploy; la ruta será `/api/nombre-estandar`.

## Uso

`POST /api/nombre-estandar`

```json
{
	"nombreAlumno": "Raúl Peña",
	"tipoDocumento": "acta_nacimiento",
	"extension": "pdf"
}
```

Respuesta `200`:

```json
{
	"nombreTecnico": "raul_pena_acta_nacimiento.pdf",
	"slugAlumno": "raul_pena",
	"slugTipo": "acta_nacimiento",
	"extension": "pdf"
}
```

Tipos permitidos: `acta_nacimiento`, `curp`, `ine_tutor`, `comprobante_domicilio`, `certificado_medico`.

CORS: `*` (ajusta en producción si lo necesitas restringido a tu dominio AIDA).

## Relación con aida-web

La app Next ya incluye la misma lógica en `src/lib/nombre-archivo.ts`. Esta API sirve para **otros servicios** o para centralizar la regla en un solo despliegue.
