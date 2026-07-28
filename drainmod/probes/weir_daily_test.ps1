# Does the weir setting actually drive the hydrology, or is it echoed and ignored?
#
# Three runs, each in its own output folder so nothing collides, all with the
# printout flag set to 1 so DRAINMOD writes the daily series:
#
#   A  mode 2 (controlled), weir 1120  -> clamps to 100 cm, the drain depth
#   B  mode 2 (controlled), weir 1030  -> 30 cm for June through September
#   C  mode 1 (conventional), weir 1030 -> same weir, different mode
#
# A vs B answers whether the weir does anything. B vs C answers whether the
# drainage mode is what activates it. Originals are never touched.

$ErrorActionPreference = "Stop"
$dm = "C:\Drainmod7"; $work = "C:\Drainmod7\_weirTest"; $mac = "\\Mac\Home\Desktop"
Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue

function Build($tag, $mode, $raiseWeir) {
  $out = "$work\$tag"
  New-Item -ItemType Directory -Force -Path $out | Out-Null
  $gen = "$work\$tag.gen"; $prj = "$work\$tag.prj"
  Copy-Item "$dm\inputs\CDP.gen" $gen -Force
  Copy-Item "$dm\inputs\CDP.prj" $prj -Force

  $g = Get-Content $gen

  # daily output, and send it to this variant's own folder
  $i = ($g | Select-String "Printout and Input Control").LineNumber
  $g[$i] = " 1 100 $out"

  # drainage mode is the single integer right after the section header
  $j = ($g | Select-String "Drainage System Design").LineNumber
  $g[$j] = " $mode"

  # the twelve monthly weir fields, five characters each
  for ($k = 0; $k -lt $g.Count; $k++) {
    if ($g[$k] -match '^(\s*1120){12}\s*$') {
      $f = 0..11 | ForEach-Object { $g[$k].Substring($_ * 5, 5) }
      if ($raiseWeir) { foreach ($m in 5,6,7,8) { $f[$m] = " 1030" } }
      $g[$k] = ($f -join ""); break
    }
  }
  Set-Content $gen $g -Encoding ASCII

  $p = Get-Content $prj
  $p = $p -replace '(?i)^Hydrology=.*', "Hydrology=$gen"
  Set-Content $prj $p -Encoding ASCII

  Push-Location $dm
  & "$dm\DMHYDRO.exe" $prj 2>&1 | Out-Null
  Pop-Location

  $day = Get-ChildItem $out -Filter "*.DAY" -File -ErrorAction SilentlyContinue |
         Select-Object -First 1
  if ($day) {
    Copy-Item $day.FullName "$mac\dm_weir\$tag.DAY" -Force
    Write-Host ("  {0}: mode {1}, weir {2,-8} -> {3} ({4:N0} bytes)" -f `
      $tag, $mode, $(if ($raiseWeir) {"30cm Jun-Sep"} else {"unchanged"}), $day.Name, $day.Length)
  } else {
    Write-Host ("  {0}: mode {1} -> NO .DAY produced" -f $tag, $mode)
    Get-ChildItem $out -File | ForEach-Object { Write-Host "        $($_.Name)" }
  }
  # echo back what DRAINMOD understood the weir to be
  $o = Get-ChildItem $out -Filter "*.OUT" -File -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($o) {
    $t = Get-Content $o.FullName
    $w = ($t | Select-String "WEIR DEPTH")
    $w | ForEach-Object { Write-Host "        eco: $($_.Line.Trim())" }
  }
}

New-Item -ItemType Directory -Force -Path "$mac\dm_weir" | Out-Null
Write-Host "=== tres rodadas ==="
Build "A_mode2_livre"     2 $false
Build "B_mode2_vertedouro" 2 $true
Build "C_mode1_vertedouro" 1 $true

Write-Host "`ncopiado para $mac\dm_weir"
