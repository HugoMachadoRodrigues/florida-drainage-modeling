# Same weir test, on DRAINMOD 6. Probes the installation first, because the
# layout may differ from 7, then runs A/B if it finds what it needs.
#
#   A  weir left alone
#   B  weir raised to 30 cm, June through September
#
# If the daily series is identical, version 6 ignores the weir too, and the
# behaviour is by design rather than a beta regression.

$ErrorActionPreference = "Continue"
$v6  = "C:\DrainMod"
$mac = "\\Mac\Home\Desktop"
New-Item -ItemType Directory -Force -Path "$mac\dm_v6" | Out-Null

Write-Host "=== executaveis em $v6 ==="
Get-ChildItem $v6 -Recurse -Include *.exe -File -ErrorAction SilentlyContinue |
  ForEach-Object {
    $sub = ""
    try {
      $fs = [IO.File]::OpenRead($_.FullName); $br = New-Object IO.BinaryReader($fs)
      $fs.Seek(0x3C,'Begin')|Out-Null; $pe = $br.ReadInt32()
      $fs.Seek($pe+24+68,'Begin')|Out-Null; $s = $br.ReadUInt16(); $fs.Close()
      $sub = @{2="GUI";3="CONSOLE"}[[int]$s]
    } catch {}
    Write-Host ("   {0,10}  {1,-8} {2}" -f $_.Length, $sub, $_.FullName.Substring($v6.Length+1))
  }

Write-Host "`n=== projetos de exemplo (.prj / .gen) ==="
Get-ChildItem $v6 -Recurse -Include *.prj,*.gen -File -ErrorAction SilentlyContinue |
  Select-Object -First 40 | ForEach-Object {
    Write-Host ("   {0,8}  {1}" -f $_.Length, $_.FullName.Substring($v6.Length+1)) }

# --- localizar o motor de hidrologia e um projeto com drenagem controlada ---
$eng = Get-ChildItem $v6 -Recurse -Filter "DMHYDRO*.exe" -File -EA SilentlyContinue | Select-Object -First 1
if (-not $eng) { $eng = Get-ChildItem $v6 -Recurse -Include *.exe -File -EA SilentlyContinue |
                        Where-Object { $_.Name -match 'HYDRO|DRAIN' -and $_.Name -notmatch 'unins' } | Select-Object -First 1 }
Write-Host "`nmotor: $($eng.FullName)"

$gen = Get-ChildItem $v6 -Recurse -Filter "CDP.gen" -File -EA SilentlyContinue | Select-Object -First 1
if (-not $gen) {
  # qualquer .gen cujo modo (linha apos o cabecalho de drenagem) seja 2
  $gen = Get-ChildItem $v6 -Recurse -Include *.gen -File -EA SilentlyContinue | Where-Object {
     $g = Get-Content $_.FullName; $i = ($g | Select-String "Drainage System Design").LineNumber
     $i -and $g[$i].Trim() -eq "2" } | Select-Object -First 1
}
Write-Host "projeto: $($gen.FullName)"
if (-not $eng -or -not $gen) { Write-Host "`nfaltou motor ou projeto -- pare aqui e me mande a listagem acima"; exit }

$prj = Get-ChildItem $gen.DirectoryName -Filter "$($gen.BaseName).prj" -EA SilentlyContinue | Select-Object -First 1
Write-Host "prj:     $($prj.FullName)"

Write-Host "`n=== a linha mensal do vertedouro em $($gen.Name) ==="
$g0 = Get-Content $gen.FullName
$j  = ($g0 | Select-String "Drainage System Design").LineNumber
$g0[($j-1)..($j+6)] | ForEach-Object { Write-Host "   $_" }

# --- montar e rodar as duas variantes ---
$work = "$v6\_weirTest"; Remove-Item $work -Recurse -Force -EA SilentlyContinue
foreach ($tag in @("A_livre","B_vertedouro")) {
  $out = "$work\$tag"; New-Item -ItemType Directory -Force -Path $out | Out-Null
  $ng = "$work\$tag.gen"; $np = "$work\$tag.prj"
  Copy-Item $gen.FullName $ng -Force
  if ($prj) { Copy-Item $prj.FullName $np -Force }

  $g = Get-Content $ng
  $i = ($g | Select-String "Printout and Input Control").LineNumber
  if ($i) { $g[$i] = " 1 100 $out" }
  for ($k=0; $k -lt $g.Count; $k++) {
    if ($g[$k] -match '^(\s*1\d{3}){12}\s*$') {
      $f = 0..11 | ForEach-Object { $g[$k].Substring($_*5,5) }
      if ($tag -eq "B_vertedouro") { foreach ($m in 5,6,7,8) { $f[$m] = " 1030" } }
      $g[$k] = ($f -join ""); Write-Host "   $tag linha mensal: $($g[$k])"; break
    }
  }
  Set-Content $ng $g -Encoding ASCII
  if ($prj) {
    $p = Get-Content $np; $p = $p -replace '(?i)^Hydrology=.*', "Hydrology=$ng"
    Set-Content $np $p -Encoding ASCII
    $arg = $np
  } else { $arg = $ng }

  Push-Location $eng.DirectoryName
  & $eng.FullName $arg 2>&1 | Select-Object -Last 3 | ForEach-Object { Write-Host "      $_" }
  Pop-Location
  Get-ChildItem $out -File -EA SilentlyContinue | ForEach-Object {
    Copy-Item $_.FullName "$mac\dm_v6\$tag`_$($_.Name)" -Force }
}
Write-Host "`n=== saidas ==="
Get-ChildItem "$mac\dm_v6" -File | ForEach-Object { Write-Host ("   {0,9}  {1}" -f $_.Length, $_.Name) }
