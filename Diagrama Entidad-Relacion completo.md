# Diagrama Entidad-Relacion completo

Este documento define el DER solicitado para la API propia de AIDA, cubriendo:
- `usuarios`
- `perfiles`
- `expedientes`
- `documentos`
- `plantillas`
- `muro_social`
- `auditoria`

Se incluye:
1. Modelo canonico (recomendado para web + movil).
2. Mapeo al esquema actual de Supabase.

## 1) DER canonico (web + movil)

```mermaid
erDiagram
	USUARIOS ||--|| PERFILES : "tiene"
	USUARIOS ||--o{ EXPEDIENTES : "posee"
	EXPEDIENTES ||--o{ DOCUMENTOS : "contiene"
	USUARIOS ||--o{ DOCUMENTOS : "sube"
	USUARIOS ||--o{ PLANTILLAS : "crea"
	PLANTILLAS ||--o{ DOCUMENTOS : "genera"
	USUARIOS ||--o{ MURO_SOCIAL : "publica"
	EXPEDIENTES ||--o{ MURO_SOCIAL : "contexto"
	USUARIOS ||--o{ AUDITORIA : "ejecuta_accion"
	DOCUMENTOS ||--o{ AUDITORIA : "traza_cambios"
	PLANTILLAS ||--o{ AUDITORIA : "traza_cambios"
	EXPEDIENTES ||--o{ AUDITORIA : "traza_cambios"

	USUARIOS {
		uuid id PK
		string tipo_usuario "alumno|orientador|admin"
		string email
		string password_hash
		boolean activo
		timestamptz created_at
		timestamptz updated_at
	}

	PERFILES {
		uuid id PK
		uuid usuario_id FK
		string nombre_completo
		string telefono
		string avatar_url
		jsonb metadata
		timestamptz created_at
		timestamptz updated_at
	}

	EXPEDIENTES {
		uuid id PK
		uuid usuario_alumno_id FK
		string folio
		string estado "abierto|en_revision|cerrado"
		uuid carrera_id FK
		uuid grupo_id FK
		timestamptz fecha_apertura
		timestamptz fecha_cierre
		timestamptz created_at
		timestamptz updated_at
	}

	DOCUMENTOS {
		uuid id PK
		uuid expediente_id FK
		uuid subido_por_usuario_id FK
		uuid plantilla_id FK "nullable"
		string tipo_documento
		string estado_revision "pendiente|aprobado|rechazado"
		string ruta_storage
		string mime_type
		bigint tamano_bytes
		text motivo_rechazo
		boolean validacion_automatica
		jsonb metadata_ocr
		timestamptz created_at
		timestamptz updated_at
	}

	PLANTILLAS {
		uuid id PK
		uuid creado_por_usuario_id FK
		string nombre
		text html_plantilla
		jsonb definicion_relleno
		boolean activa
		timestamptz created_at
		timestamptz updated_at
	}

	MURO_SOCIAL {
		uuid id PK
		uuid autor_usuario_id FK
		uuid expediente_id FK "nullable"
		string tipo_publicacion "post|comentario|aviso|adjunto"
		text contenido
		jsonb adjuntos
		boolean visible
		timestamptz created_at
		timestamptz updated_at
	}

	AUDITORIA {
		uuid id PK
		uuid usuario_id FK
		string accion
		string entidad "usuarios|expedientes|documentos|plantillas|muro_social"
		uuid entidad_id
		jsonb payload
		string ip
		string user_agent
		timestamptz created_at
	}
```

## 2) Campos clave por tabla

### `usuarios`
- PK: `id`
- Unicos sugeridos: `email`
- Campo funcional clave: `tipo_usuario`

### `perfiles`
- PK: `id`
- FK: `usuario_id -> usuarios.id` (1:1)
- Campo funcional clave: `nombre_completo`

### `expedientes`
- PK: `id`
- FK: `usuario_alumno_id -> usuarios.id`
- Campos funcionales clave: `folio`, `estado`, `carrera_id`, `grupo_id`

### `documentos`
- PK: `id`
- FK: `expediente_id -> expedientes.id`
- FK: `subido_por_usuario_id -> usuarios.id`
- FK opcional: `plantilla_id -> plantillas.id`
- Campos funcionales clave: `tipo_documento`, `estado_revision`, `ruta_storage`, `validacion_automatica`

### `plantillas`
- PK: `id`
- FK: `creado_por_usuario_id -> usuarios.id`
- Campos funcionales clave: `nombre`, `html_plantilla`, `definicion_relleno`

### `muro_social`
- PK: `id`
- FK: `autor_usuario_id -> usuarios.id`
- FK opcional: `expediente_id -> expedientes.id`
- Campos funcionales clave: `tipo_publicacion`, `contenido`, `adjuntos`

### `auditoria`
- PK: `id`
- FK: `usuario_id -> usuarios.id`
- Campos funcionales clave: `accion`, `entidad`, `entidad_id`, `payload`

## 3) Mapeo al esquema actual de Supabase (AIDA hoy)

Como hoy la base real usa nombres historicos, el mapeo es:

- `usuarios`
	- Alumno: `public.cuentas_alumno`
	- Orientador: `public.orientadores`
- `perfiles`
	- Alumno: `public.padron_alumnos` (nombre, carrera, grupo, matricula)
- `expedientes`
	- Expediente funcional del alumno: `public.cuentas_alumno` + `public.padron_alumnos`
- `documentos`
	- `public.entregas_documento_alumno` + objeto en `Supabase Storage`
- `plantillas`
	- `public.orientador_plantillas`
- `muro_social`
	- No existe tabla dedicada aun (pendiente)
- `auditoria`
	- `public.logs`

## 4) Relaciones reales principales (schema actual)

- `padron_alumnos.grupo_token_id -> grupo_tokens.id`
- `padron_alumnos.institucion_grupo_id -> institucion_grupos.id`
- `padron_alumnos.carrera_id -> carreras.id`
- `cuentas_alumno.padron_id -> padron_alumnos.id` (1:1)
- `entregas_documento_alumno.cuenta_id -> cuentas_alumno.id` (1:N)
- `grupo_tokens.institucion_grupo_id -> institucion_grupos.id`
- `periodo_institucion_grupos.periodo_id -> orientador_semestre_fechas.id`
- `periodo_institucion_grupos.institucion_grupo_id -> institucion_grupos.id`

## 5) Recomendacion de implementacion

Para no romper la app actual:
- Mantener tablas actuales.
- Exponer el modelo canonico en API propia (DTOs).
- Agregar tabla `muro_social` nueva y relaciones con `usuarios`/`expedientes`.
- Evolucionar gradualmente a `usuarios` unificado (alumno + orientador) solo cuando sea necesario.
