# Configuracion de politicas RLS AIDA

Documento de referencia para politicas de acceso por rol en Supabase.

## Objetivo

Aplicar control por rol y propiedad de datos:
- Alumno: solo su expediente y sus documentos.
- Orientador: solo expedientes/documentos de alumnos de sus grupos asignados.
- Admin: acceso total.

## Script ejecutable

Archivo:
- `aida-web/supabase/rls_politicas_por_rol.sql`

Incluye:
- Tabla pivote `orientador_institucion_grupos`.
- Funciones helper para leer claims JWT (`rol`, `orientador_id`, `cuenta_id`, `padron_id`).
- Politicas RLS por tabla.

## Matriz de acceso por tabla

### `orientadores`
- `admin`: CRUD total.
- `orientador`: solo lectura/actualizacion de su propio registro.
- `alumno`: sin acceso.

### `orientador_institucion_grupos`
- `admin`: CRUD total.
- `orientador/alumno`: sin acceso directo.

### `institucion_grupos`
- `admin`: CRUD total.
- `orientador`: lectura de grupos que le fueron asignados.
- `alumno`: sin acceso.

### `grupo_tokens`
- `admin`: CRUD total.
- `orientador`: lectura de tokens ligados a sus grupos.
- `alumno`: sin acceso.

### `padron_alumnos` (expediente base)
- `admin`: CRUD total.
- `alumno`: lectura solo de su `padron_id`.
- `orientador`: lectura y actualizacion solo de padrones de sus grupos.

### `cuentas_alumno`
- `admin`: CRUD total.
- `alumno`: lectura/actualizacion de su `cuenta_id`.
- `orientador`: lectura de cuentas pertenecientes a alumnos de sus grupos.

### `entregas_documento_alumno` (documentos)
- `admin`: CRUD total.
- `alumno`: CRUD solo de filas con su `cuenta_id`.
- `orientador`: lectura y actualizacion de entregas de alumnos de sus grupos.

### `orientador_plantillas`
- `admin`: CRUD total.
- `orientador`: CRUD total (muro compartido entre orientadores).
- `alumno`: sin acceso.

### `logs` (auditoria)
- `admin`: lectura/escritura total.
- `orientador`: lectura de logs propios (`actor_tipo='orientador'` y `actor_id` igual al suyo).
- `alumno`: lectura de logs propios (`actor_tipo='alumno'` y `actor_id` igual a su cuenta).

### `carreras`
- `admin`: CRUD total.
- `orientador` y `alumno`: solo lectura.

### `orientador_semestre_fechas`
- `admin`: CRUD total.
- `orientador`: lectura y actualizacion.
- `alumno`: sin acceso.

### `periodo_institucion_grupos`
- `admin`: CRUD total.
- `orientador`: CRUD solo para sus grupos asignados.
- `alumno`: sin acceso.

## Regla clave solicitada

"Orientadores solo ven expedientes de sus alumnos" queda implementada por:
- Asignacion de grupos al orientador en `orientador_institucion_grupos`.
- Predicados:
	- `public.rls_orientador_tiene_grupo(...)`
	- `public.rls_orientador_ve_padron(...)`
	- `public.rls_orientador_ve_cuenta(...)`
- Politicas sobre:
	- `padron_alumnos`
	- `cuentas_alumno`
	- `entregas_documento_alumno`

## Como ejecutar en Supabase

1. Abrir SQL Editor de Supabase.
2. Ejecutar `schema.sql` (si aun no esta aplicado).
3. Ejecutar `aida-web/supabase/rls_politicas_por_rol.sql`.
4. Poblar asignaciones orientador-grupo.

Ejemplo minimo:

```sql
insert into public.orientador_institucion_grupos (orientador_id, institucion_grupo_id)
values
	('<uuid_orientador>', '<uuid_grupo>');
```

## Claims JWT esperados para RLS

La politica lee estos claims (si existen):
- `rol` o `role`: `alumno | orientador | admin`
- `orientador_id` o `orientadorId`
- `cuenta_id` o `cuentaId`
- `padron_id` o `padronId`

## Nota operativa importante

Si usas `service_role` para todas las consultas, RLS puede omitirse por privilegios de bypass.

Para que estas politicas realmente gobiernen lecturas/escrituras en runtime:
- usar un rol sin `bypassrls`, o
- habilitar evaluacion de RLS en el contexto de ejecucion correspondiente.
