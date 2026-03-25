# ocr-pro

Biblioteca **sin dependencias de runtime** para la validación OCR **por categoría**: solo se ejecuta el módulo del trámite elegido (menos ruido, mejor precisión).

## Integración con AIDA Web

1. Tu API HTTP (Vercel u otro servidor) recibe el archivo y obtiene texto (OCR).
2. Llama a `ejecutarValidacionFragmentada(textoPlano, tipo, referenciaAlumno)` de este paquete.
3. Responde a `aida-web` con JSON: `{ "seguroValidado": boolean, "mensajeAdvertencia"?: string }`  
   Ver contrato en `aida-web` (`AIDA_OCR_API_URL`).

## Tipos de documento y metadatos esperados

| Tipo | Tags extraídos (referencia) |
|------|-----------------------------|
| `acta_nacimiento` | Nombre completo, fecha nacimiento, folio, nombres de padres |
| `curp` | CURP 18 chars, nombre, entidad federativa |
| `ine_tutor` | Nombre tutor, clave elector/OCR ID, vigencia |
| `comprobante_domicilio` | Fecha emisión, dirección, titular |
| `certificado_medico` | Nombre alumno, fecha expedición, cédula médico |

## Estado actual

Los extractores usan **regex de ejemplo** y utilidades de texto. Sustituye o amplía en cada `modulos/*.ts` cuando conectes tu motor OCR real.

## Scripts

```bash
npm install
npm run check
npm run build
```
