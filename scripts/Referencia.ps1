param([string]$Path="$PSScriptRoot\..\samples\ordenes.csv")
$ErrorActionPreference='Stop'
$seen=@{}
$ci=[cultureinfo]::InvariantCulture
if (-not (Test-Path -LiteralPath $Path -PathType Leaf)){throw 'Entrada ausente'}
if ((Get-Content -LiteralPath $Path -TotalCount 1) -cne 'Id,Producto,Cantidad,Precio'){throw 'Cabecera incorrecta'}
foreach($row in (Import-Csv -LiteralPath $Path)){
 $id=$row.Id.Trim()
 $total=$null
 $estado=if(!$id -or !$row.Producto.Trim()){'Falta campo'}
 elseif($id -notmatch '^OC-[0-9]{3}$'){'Id invalido'}
 elseif($seen.ContainsKey($id)){'Duplicado'}
 elseif($row.Cantidad -notmatch '^[1-9][0-9]{0,5}$'){'Cantidad invalida'}
 elseif($row.Precio -notmatch '^[0-9]{1,9}(\.[0-9]{1,2})?$' -or [decimal]::Parse($row.Precio,$ci) -le 0){'Precio invalido'}
 else{
  $seen[$id]=$true
  $total=([decimal]::Parse($row.Precio,$ci)*[int]$row.Cantidad).ToString('F2',$ci)
  'OK'
 }
 [pscustomobject]@{Id=$id;Estado=$estado;Total=$total}
}
