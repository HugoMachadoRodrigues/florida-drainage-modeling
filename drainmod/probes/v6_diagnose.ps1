# Why did DMHYDRO 6 stop? Establish a working baseline before changing anything.
$v6 = "C:\DrainMod"; $mac = "\\Mac\Home\Desktop"
New-Item -ItemType Directory -Force -Path "$mac\dm_v6" | Out-Null

Write-Host "=== o .PRJ da versao 6, inteiro ==="
Get-Content "$v6\inputs\CDP.prj" | Select-Object -First 60 | ForEach-Object { Write-Host "   $_" }

Write-Host "`n=== o .GEN da versao 6, cabecalho e controle de impressao ==="
$g = Get-Content "$v6\inputs\CDP.gen"
$g[0..6] | ForEach-Object { Write-Host "   $_" }

Write-Host "`n=== rodada 1: projeto ORIGINAL, sem tocar em nada ==="
Push-Location $v6
& "$v6\DMHYDRO.exe" "$v6\inputs\CDP.prj" 2>&1 | ForEach-Object { Write-Host "   $_" }
Pop-Location

Write-Host "`n=== o que apareceu em OUTPUTS depois disso ==="
Get-ChildItem "$v6\outputs","$v6\OUTPUTS" -File -EA SilentlyContinue |
  Sort-Object LastWriteTime -Descending | Select-Object -First 12 |
  ForEach-Object { Write-Host ("   {0,9}  {1}  {2}" -f $_.Length, $_.LastWriteTime.ToString("HH:mm:ss"), $_.Name) }

Write-Host "`n=== DMHYDRO 6 chamado sem argumento (mensagem de uso) ==="
Push-Location $v6
& "$v6\DMHYDRO.exe" 2>&1 | Select-Object -First 6 | ForEach-Object { Write-Host "   $_" }
Pop-Location

Write-Host "`n=== BatchRun.exe: strings de uso ==="
try {
  $b = [IO.File]::ReadAllBytes("$v6\BatchRun.exe")
  $sb = New-Object Text.StringBuilder; $out = New-Object Collections.Generic.List[string]
  foreach ($ch in $b) {
    if ($ch -ge 32 -and $ch -le 126) { [void]$sb.Append([char]$ch) }
    else { if ($sb.Length -ge 5) { [void]$out.Add($sb.ToString()) }; [void]$sb.Clear() }
  }
  $out | Where-Object { $_ -match '(?i)usage|\.prj|\.lst|batch|argument|/\?' } |
    Select-Object -Unique -First 20 | ForEach-Object { Write-Host "   $_" }
} catch { Write-Host "   (nao consegui ler)" }

Copy-Item "$v6\inputs\CDP.prj","$v6\inputs\CDP.gen" "$mac\dm_v6\" -Force -EA SilentlyContinue
Write-Host "`ncopiei CDP.prj e CDP.gen da v6 para $mac\dm_v6"
