# DRAINMOD 6: repair the stale paths in the shipped example, get a baseline that
# runs, then repeat the weir test.
#
# The example .PRJ files point at C:\Program Files\..., a default install
# directory that no longer exists. Every path is rewritten to the real install
# root before anything else is attempted.

$ErrorActionPreference = "Continue"
$v6 = "C:\DrainMod"; $mac = "\\Mac\Home\Desktop"; $work = "$v6\_test"
Remove-Item $work -Recurse -Force -EA SilentlyContinue
New-Item -ItemType Directory -Force -Path $work, "$mac\dm_v6b" | Out-Null

function Fix-Paths($file) {
  (Get-Content $file) -replace [regex]::Escape("C:\Program Files\"), "$v6\" |
    ForEach-Object { $_.TrimEnd() } | Set-Content $file -Encoding ASCII
}

function Run($tag, $raiseWeir) {
  $out = "$work\$tag"; New-Item -ItemType Directory -Force -Path $out | Out-Null
  $gen = "$work\$tag.gen"; $prj = "$work\$tag.prj"
  Copy-Item "$v6\inputs\CDP.gen" $gen -Force
  Copy-Item "$v6\inputs\CDP.prj" $prj -Force
  Fix-Paths $gen; Fix-Paths $prj

  $g = Get-Content $gen
  $i = ($g | Select-String "Printout and Input Control").LineNumber
  if ($i) { $g[$i] = " 1 100 $out" }
  for ($k = 0; $k -lt $g.Count; $k++) {
    if ($g[$k] -match '^(\s*1\d{3}){12}\s*$') {
      $f = 0..11 | ForEach-Object { $g[$k].Substring($_*5,5) }
      if ($raiseWeir) { foreach ($m in 5,6,7,8) { $f[$m] = " 1030" } }
      $g[$k] = ($f -join ""); Write-Host "   $tag weir: $($g[$k])"; break
    }
  }
  Set-Content $gen $g -Encoding ASCII
  $p = (Get-Content $prj) -replace '(?i)^Hydrology=.*', "Hydrology=$gen"
  Set-Content $prj $p -Encoding ASCII

  Push-Location $v6
  $log = & "$v6\DMHYDRO.exe" $prj 2>&1
  Pop-Location
  $log | Select-Object -Last 5 | ForEach-Object { Write-Host "      $_" }

  Get-ChildItem $out -File -EA SilentlyContinue | ForEach-Object {
    Write-Host ("      -> {0,9}  {1}" -f $_.Length, $_.Name)
    Copy-Item $_.FullName "$mac\dm_v6b\$tag`_$($_.Name)" -Force
  }
}

Write-Host "=== A: projeto reparado, vertedouro intocado ==="
Run "A" $false
Write-Host "`n=== B: mesmo projeto, vertedouro a 30 cm de junho a setembro ==="
Run "B" $true

Write-Host "`n=== os pares CONV / CTRL que ja vem prontos na v6 ==="
foreach ($n in "NC-PLYM-CRNCRN-CONV","NC-PLYM-CRNCRN-CTRL") {
  $s = "$v6\inputs\$n.gen"
  if (Test-Path $s) {
    $g = Get-Content $s
    $j = ($g | Select-String "Drainage System Design").LineNumber
    Write-Host "   --- $n ---"
    $g[$j..($j+6)] | ForEach-Object { Write-Host "     $_" }
    Copy-Item $s "$mac\dm_v6b\" -Force
  } else { Write-Host "   $n nao encontrado em inputs\" }
}
Write-Host "`ncopiado para $mac\dm_v6b"
