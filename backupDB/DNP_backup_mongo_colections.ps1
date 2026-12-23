
# --- CONFIGURACIÓN ---
$URI = "mongodb://localhost:27017/delNorteProp"
$COLECCIONES = @("contratos", "databancarias", "dataservices", "recibos", "services")

# --- PREPARACIÓN DE CARPETAS ---
$FECHA = Get-Date -Format "dd-MM-yyyy"
$CARPETA_BACKUP = Join-Path -Path $PSScriptRoot -ChildPath "backup_$FECHA"
New-Item -ItemType Directory -Force -Path $CARPETA_BACKUP | Out-Null

Write-Host "Iniciando backup en: $CARPETA_BACKUP`n" -ForegroundColor Cyan

# --- BUCLE DE EXPORTACIÓN ---
foreach ($COL in $COLECCIONES) {
    $ARCHIVO_SALIDA = Join-Path -Path $CARPETA_BACKUP -ChildPath "${COL}_${FECHA}.json"
    Write-Host "Exportando '$COL'..." -NoNewline

    # Ejecuta mongosh y fuerza UTF-8 sin BOM para evitar problemas de caracteres (tildes, ñ)
    $resultado = mongosh $URI --quiet --eval "
        const docs = db.getCollection('$COL').find({}).toArray();
        print(EJSON.stringify(docs, null, 2));
    "
    
    [System.IO.File]::WriteAllLines($ARCHIVO_SALIDA, $resultado)
    Write-Host " [OK]" -ForegroundColor Green
}

Write-Host "`n✅ Proceso finalizado." -ForegroundColor Cyan

