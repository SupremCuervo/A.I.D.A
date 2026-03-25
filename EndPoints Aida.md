# EndPoints Aida

Definicion de endpoints necesarios de la API propia para la app web y movil.

## 1) Web - pantallas y endpoints

### Pantalla: `Landing` (`/`)
- API propia usada:
	- No consume endpoints.
- Supabase usado:
	- No aplica.
- OCR usado:
	- No aplica.

### Pantalla: `Acceso Alumno` (`/alumno`)
- API propia usada:
	- `GET /api/alumno/sesion`
	- `GET /api/alumno/paso-clave`
	- `POST /api/alumno/validar-clave`
	- `POST /api/alumno/acceso`
- Supabase usado (a traves de esos endpoints):
	- `REST /rest/v1/grupo_tokens`
	- `REST /rest/v1/padron_alumnos`
	- `REST /rest/v1/cuentas_alumno`
	- `REST /rest/v1/institucion_grupos`
- OCR usado:
	- No se usa actualmente.

### Pantalla: `Panel Alumno` (`/alumno/panel`)
- API propia usada:
	- `GET /api/alumno/sesion`
	- `GET /api/alumno/carrera`
	- `POST /api/alumno/salir`
	- `GET /api/alumno/documentos` (componente MisDocumentos)
	- `POST /api/alumno/subir-documento` (componente MisDocumentos)
	- `GET /api/alumno/documento/descargar?tipo=...` (componente MisDocumentos)
- Supabase usado (a traves de esos endpoints):
	- `REST /rest/v1/padron_alumnos`
	- `REST /rest/v1/grupo_tokens`
	- `REST /rest/v1/institucion_grupos`
	- `REST /rest/v1/carreras`
	- `REST /rest/v1/entregas_documento_alumno`
	- `Storage /storage/v1/object/{bucket}` (subida/descarga de archivos)
- OCR usado:
	- No se usa actualmente en produccion.
	- Nota: `POST /api/alumno/subir-documento` deja un punto de extension para OCR, pero hoy queda en revision manual.

### Pantalla: `Acceso Orientador` (`/orientador`)
- API propia usada:
	- `POST /api/orientador/acceso`
- Supabase usado (a traves de ese endpoint):
	- `REST /rest/v1/orientadores`
- OCR usado:
	- No aplica.

### Pantalla: `Panel Orientador` (`/orientador/panel`)
- API propia usada:
	- `GET /api/orientador/sesion`
	- `POST /api/orientador/salir`
	- `GET|POST /api/orientador/carreras`
	- `GET /api/orientador/grupos`
	- `GET /api/orientador/periodos-academicos`
	- `GET|POST /api/orientador/semestre-fechas`
	- `GET /api/orientador/periodos-academicos/:periodoId/grupos`
	- `GET /api/orientador/periodos-academicos/:periodoId/alumnos?institucionGrupoId=...`
	- `GET|POST /api/orientador/plantillas`
	- `PUT|DELETE /api/orientador/plantillas/:id`
	- `POST /api/orientador/importar-alumnos-xml`
	- `POST /api/orientador/importar-alumnos-lote`
	- `POST /api/orientador/grupo-token`
	- `POST /api/orientador/grupo-token/lote`
	- `POST /api/orientador/grupo-token/importar-xml`
	- `POST /api/orientador/grupo-fecha-limite`
	- `GET /api/orientador/archivo-muerto/alumnos?...`
	- `POST /api/orientador/archivo-muerto/archivar`
	- `POST /api/orientador/archivo-muerto/reactivar`
	- `GET /api/orientador/documento/descargar?...`
	- `GET /api/orientador/expediente-zip?cuentaId=...`
	- `GET /api/orientador/plantillas/:id/pdf`
- Supabase usado (a traves de esos endpoints):
	- `REST /rest/v1/carreras`
	- `REST /rest/v1/institucion_grupos`
	- `REST /rest/v1/grupo_tokens`
	- `REST /rest/v1/padron_alumnos`
	- `REST /rest/v1/periodo_institucion_grupos`
	- `REST /rest/v1/orientador_semestre_fechas`
	- `REST /rest/v1/orientador_plantillas`
	- `REST /rest/v1/entregas_documento_alumno`
	- `REST /rest/v1/cuentas_alumno`
	- `REST /rest/v1/logs`
	- `Storage /storage/v1/object/{bucket}`
- OCR usado:
	- No se usa actualmente.

### Pantalla: `Detalle Grupo` (`/orientador/panel/grupo/:grupoTokenId`)
- API propia usada:
	- `GET /api/orientador/logs`
	- `GET|PUT /api/orientador/grupo/:grupoTokenId/alumnos`
	- `POST /api/orientador/grupo/:grupoTokenId/grado-masivo`
	- `POST /api/orientador/grupo/:grupoTokenId/carrera-masiva`
	- `GET|POST /api/orientador/grupo/:grupoTokenId/matriculas`
	- `GET|PUT|DELETE /api/orientador/padron/:padronId`
	- `GET /api/orientador/expediente/:cuentaId`
	- `POST /api/orientador/subir-documento`
	- `POST|DELETE /api/orientador/documento/adjunto`
	- `POST /api/orientador/archivo-muerto/archivar`
	- `GET /api/orientador/documento/descargar?...`
	- `GET /api/orientador/expediente-zip?cuentaId=...`
- Supabase usado (a traves de esos endpoints):
	- `REST /rest/v1/padron_alumnos`
	- `REST /rest/v1/carreras`
	- `REST /rest/v1/entregas_documento_alumno`
	- `REST /rest/v1/grupo_tokens`
	- `REST /rest/v1/institucion_grupos`
	- `REST /rest/v1/cuentas_alumno`
	- `REST /rest/v1/logs`
	- `Storage /storage/v1/object/{bucket}`
- OCR usado:
	- No se usa actualmente.

### Pantalla: `Detalle Alumno` (`/orientador/panel/alumno/:cuentaId`)
- API propia usada:
	- `GET /api/orientador/expediente/:cuentaId`
	- `POST /api/orientador/entrega`
	- `POST /api/orientador/subir-documento`
	- `PUT|DELETE /api/orientador/padron/:padronId`
	- `GET /api/orientador/documento/descargar?...`
	- `GET /api/orientador/expediente-zip?cuentaId=...`
- Supabase usado (a traves de esos endpoints):
	- `REST /rest/v1/cuentas_alumno`
	- `REST /rest/v1/padron_alumnos`
	- `REST /rest/v1/carreras`
	- `REST /rest/v1/entregas_documento_alumno`
	- `Storage /storage/v1/object/{bucket}`
- OCR usado:
	- No se usa actualmente.

### Pantalla: `Editor de Plantillas` (`/orientador/panel/plantillas/:plantillaId/editar`)
- API propia usada:
	- `GET /api/orientador/plantillas`
	- `GET|POST /api/orientador/plantillas/:plantillaId/definicion-relleno`
	- `POST /api/orientador/plantillas/:plantillaId/rellenar?padronId=...`
	- `GET /api/orientador/plantillas/:plantillaId/pdf`
- Supabase usado (a traves de esos endpoints):
	- `REST /rest/v1/orientador_plantillas`
	- `REST /rest/v1/padron_alumnos`
	- `REST /rest/v1/carreras`
	- `Storage /storage/v1/object/{bucket}` (PDF generado/descargado segun implementacion)
- OCR usado:
	- No se usa actualmente (la UI muestra OCR como "proximamente").

## 2) Movil - definicion de endpoints necesarios

En este repositorio no existe aun una app movil con pantallas propias.  
Para movil, se recomienda reutilizar exactamente la API propia de web:

- Flujo Alumno movil:
	- `GET /api/alumno/sesion`
	- `GET /api/alumno/paso-clave`
	- `POST /api/alumno/validar-clave`
	- `POST /api/alumno/acceso`
	- `GET /api/alumno/documentos`
	- `POST /api/alumno/subir-documento`
	- `GET /api/alumno/documento/descargar?tipo=...`
	- `POST /api/alumno/salir`
- Flujo Orientador movil (si se habilita):
	- mismos endpoints de `panel`, `grupo`, `alumno` y `plantillas` listados en la seccion web.

### Supabase para movil
- Movil no debe ir directo con `service_role`.
- Debe consumir la API propia (`/api/...`), que ya centraliza acceso a:
	- `REST /rest/v1/*` (tablas)
	- `Storage /storage/v1/object/*` (documentos)

### OCR para movil
- Estado actual: ninguna pantalla consume OCR en runtime.
- Endpoint OCR requerido (pendiente de implementar en API propia):
	- `POST {AIDA_OCR_API_URL}` con contrato de respuesta:
		- `{ "seguroValidado": boolean, "mensajeAdvertencia"?: string }`
- Punto recomendado de integracion:
	- durante `POST /api/alumno/subir-documento` y/o `POST /api/orientador/subir-documento`.

## 3) Resumen ejecutivo

- Hoy, todas las pantallas consumen `API propia` (`/api/...`) y no llaman Supabase desde cliente.
- Supabase se usa del lado servidor para tablas y storage.
- OCR esta preparado a nivel de arquitectura, pero no conectado aun en flujo productivo.
