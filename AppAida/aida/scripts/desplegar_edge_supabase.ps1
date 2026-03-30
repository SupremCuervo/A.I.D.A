# Despliega las Edge Functions que usa la app móvil Aida (no modifica aida-web Next.js).
# Requisitos: Supabase CLI instalado, `supabase login` y `supabase link --project-ref TU_REF`.
#
# Uso (PowerShell), desde cualquier sitio:
#   cd "...\AppAida\aida\scripts"
#   .\desplegar_edge_supabase.ps1

$ErrorActionPreference = "Stop"

$scriptsDir = $PSScriptRoot
# scripts -> aida -> AppAida -> raíz del repo (carpeta que contiene aida-web y AppAida)
$repoRoot = Resolve-Path (Join-Path $scriptsDir "..\..\..")
$supabaseDir = Join-Path $repoRoot "aida-web\supabase"

if (-not (Test-Path $supabaseDir)) {
	Write-Error "No se encontró aida-web\supabase en: $supabaseDir"
	exit 1
}

Write-Host "Desplegando desde: $supabaseDir" -ForegroundColor Cyan
Push-Location $supabaseDir

$funcs = @(
	"orientador-sync-auth",
	"alumno-validar-clave",
	"alumno-acceso",
	"aida-data"
)

foreach ($f in $funcs) {
	Write-Host "--- deploy $f ---" -ForegroundColor Yellow
	supabase functions deploy $f
}

Pop-Location
Write-Host "Listo. Revisa en Supabase Dashboard -> Edge Functions." -ForegroundColor Green
