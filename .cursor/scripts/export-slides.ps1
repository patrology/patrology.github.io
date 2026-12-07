param(
  [Parameter(Mandatory = $true)][string]$Pptx,
  [Parameter(Mandatory = $true)][string]$OutDir,
  [int]$Width = 1600,
  [int]$Height = 900
)
# Экспорт слайдов PPTX в 01.jpg, 02.jpg... через установленный PowerPoint (COM). Новых библиотек не требуется.
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$tmp = Join-Path $env:TEMP ("pptx-export-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
$app = New-Object -ComObject PowerPoint.Application
try {
  $pres = $app.Presentations.Open((Resolve-Path $Pptx).Path, $true, $false, $false) # ReadOnly, без заголовка, без окна
  $pres.Export($tmp, 'JPG', $Width, $Height)
  $pres.Close()
} finally {
  $app.Quit()
}
Get-ChildItem $tmp -Filter '*.JPG' |
  Sort-Object { [int]($_.BaseName -replace '\D', '') } |
  ForEach-Object {
    $n = [int]($_.BaseName -replace '\D', '')
    Move-Item $_.FullName (Join-Path $OutDir ('{0:D2}.jpg' -f $n)) -Force
  }
Remove-Item $tmp -Recurse -Force
Write-Output ("Готово: " + (Get-ChildItem $OutDir -Filter '*.jpg').Count + " слайдов -> $OutDir")
