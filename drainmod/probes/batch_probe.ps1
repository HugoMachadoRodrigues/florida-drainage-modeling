# Does DRAINMOD 6 ship anything that documents or exemplifies batch running?
# Ordinary file inspection only: listing, documentation, and example inputs.

$v6 = "C:\DrainMod"; $mac = "\\Mac\Home\Desktop"
New-Item -ItemType Directory -Force -Path "$mac\dm_batch" | Out-Null

Write-Host "=== documentacao na instalacao ==="
Get-ChildItem $v6 -Recurse -Include *.chm,*.pdf,*.txt,*.doc,*.docx,*.rtf,*.hlp,*.htm,*.html `
  -File -EA SilentlyContinue | ForEach-Object {
    Write-Host ("   {0,9}  {1}" -f $_.Length, $_.FullName.Substring($v6.Length+1)) }

Write-Host "`n=== arquivos que parecem lista de lote ==="
Get-ChildItem $v6 -Recurse -Include *.lst,*.bat,*.cmd,*.lis,*.ini,*.cfg,*.dat `
  -File -EA SilentlyContinue | Where-Object { $_.Length -lt 40000 } |
  Select-Object -First 30 | ForEach-Object {
    Write-Host ("   {0,7}  {1}" -f $_.Length, $_.FullName.Substring($v6.Length+1)) }

Write-Host "`n=== pastas da instalacao ==="
Get-ChildItem $v6 -Directory -Recurse -EA SilentlyContinue | Select-Object -First 25 |
  ForEach-Object { Write-Host "   $($_.FullName.Substring($v6.Length+1))" }

Write-Host "`n=== algum arquivo mencionando BatchRun? ==="
Get-ChildItem $v6 -Recurse -Include *.txt,*.ini,*.cfg,*.htm,*.html -File -EA SilentlyContinue |
  Where-Object { $_.Length -lt 200000 } | ForEach-Object {
    $h = Select-String -Path $_.FullName -Pattern "batch" -SimpleMatch -EA SilentlyContinue
    if ($h) { Write-Host "   $($_.Name):"; $h | Select-Object -First 3 |
              ForEach-Object { Write-Host "      $($_.Line.Trim())" } } }

# leva a documentacao pequena para eu ler
Get-ChildItem $v6 -Recurse -Include *.txt,*.htm,*.html -File -EA SilentlyContinue |
  Where-Object { $_.Length -lt 100000 } | Copy-Item -Destination "$mac\dm_batch" -Force -EA SilentlyContinue
Write-Host "`ncopiei a documentacao pequena para $mac\dm_batch"
