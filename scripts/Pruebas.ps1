$ErrorActionPreference='Stop'
$ref="$PSScriptRoot\Referencia.ps1"
$dir=New-Item -ItemType Directory -Path (Join-Path $env:TEMP ([guid]::NewGuid().ToString()))
$csv=Join-Path $dir.FullName 'prueba.csv'
try{
 foreach($caso in 'Entrada ausente','Cabecera incorrecta'){
  if($caso -eq 'Cabecera incorrecta'){'Id,Precio' | Set-Content $csv}
  try { & $ref $csv; throw 'Fallo no detectado' }
  catch {if($_.Exception.Message -ne $caso){throw}}
  Copy-Item "$PSScriptRoot\..\samples\ordenes.csv" $csv -Force
  $r=& $ref $csv
  if(($r.Estado -join '|') -ne 'OK|OK|Duplicado|Cantidad invalida|Precio invalido|Falta campo|Falta campo|Precio invalido' -or $r[0].Total -ne '21601.50' -or $r[1].Total -ne '18000.00'){throw 'Resultado inesperado'}
  "OK - $caso y recuperacion de 8 filas"
 }
} finally {
 if(Test-Path -LiteralPath $csv){Remove-Item -LiteralPath $csv}
 Remove-Item -LiteralPath $dir.FullName
}
