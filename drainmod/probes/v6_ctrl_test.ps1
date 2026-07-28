# The decisive test, on NC State's own controlled-drainage example.
#
# NC-PLYM-CRNCRN-CTRL ships with a real management calendar: the weir sits at
# 150 cm most of the year and is raised to 60 cm from 15 May to 16 August, on a
# drain 100 cm deep. That is textbook controlled drainage.
#
#   CTRL_asis    the schedule as distributed
#   CTRL_flat    the same project with the weir held at 150 cm all year
#
# If those two agree, the weir does nothing, and it is not an artefact of my
# editing a subirrigation example.

$ErrorActionPreference = "Continue"
$v6 = "C:\DrainMod"; $mac = "\\Mac\Home\Desktop"; $work = "$v6\_ctrl"
Remove-Item $work -Recurse -Force -EA SilentlyContinue
New-Item -ItemType Directory -Force -Path $work, "$mac\dm_ctrl" | Out-Null

function Fix($f) {
  (Get-Content $f) -replace [regex]::Escape("C:\Program Files\"), "$v6\" |
    ForEach-Object { $_.TrimEnd() } | Set-Content $f -Encoding ASCII
}

function Run($tag, $base, $flatten) {
  $out = "$work\$tag"; New-Item -ItemType Directory -Force -Path $out | Out-Null
  $gen = "$work\$tag.gen"; $prj = "$work\$tag.prj"
  Copy-Item "$v6\inputs\$base.gen" $gen -Force
  $src = Get-ChildItem "$v6\inputs" -Filter "$base.prj" -EA SilentlyContinue
  if (-not $src) { $src = Get-ChildItem "$v6\inputs" -Filter "$base.PRJ" -EA SilentlyContinue }
  Copy-Item $src.FullName $prj -Force
  Fix $gen; Fix $prj

  $g = Get-Content $gen
  $i = ($g | Select-String "Printout and Input Control").LineNumber
  if ($i) { $g[$i] = " 1 100 $out" }
  for ($k = 0; $k -lt $g.Count; $k++) {
    if ($g[$k].Length -ge 60 -and $g[$k] -match '^[ 0-9]{60}\s*$' -and $g[$k] -notmatch '\.') {
      $f = 0..11 | ForEach-Object { $g[$k].Substring($_*5,5) }
      Write-Host "   $tag  antes: $($g[$k])"
      if ($flatten) { $f = 0..11 | ForEach-Object { " 1150" }; $g[$k] = ($f -join "") }
      Write-Host "   $tag  depois: $($g[$k])"
      break
    }
  }
  Set-Content $gen $g -Encoding ASCII
  $p = (Get-Content $prj) -replace '(?i)^Hydrology=.*', "Hydrology=$gen"
  Set-Content $prj $p -Encoding ASCII

  Push-Location $v6
  & "$v6\DMHYDRO.exe" $prj 2>&1 | Select-Object -Last 3 | ForEach-Object { Write-Host "      $_" }
  Pop-Location
  Get-ChildItem $out -File -EA SilentlyContinue | ForEach-Object {
    Copy-Item $_.FullName "$mac\dm_ctrl\$tag`_$($_.Name)" -Force }
  # echo what the model understood
  $o = Get-ChildItem $out -Filter "*.OUT" -File -EA SilentlyContinue | Select-Object -First 1
  if ($o) { (Get-Content $o.FullName) | Select-String "WEIR DEPTH" |
              ForEach-Object { Write-Host "      eco: $($_.Line.Trim())" } }
}

Write-Host "=== CTRL como distribuido ==="
Run "CTRL_asis" "NC-PLYM-CRNCRN-CTRL" $false
Write-Host "`n=== CTRL com o vertedouro achatado em 150 cm ==="
Run "CTRL_flat" "NC-PLYM-CRNCRN-CTRL" $true

Write-Host "`n=== saidas ==="
Get-ChildItem "$mac\dm_ctrl" -File | ForEach-Object { Write-Host ("   {0,9}  {1}" -f $_.Length, $_.Name) }
