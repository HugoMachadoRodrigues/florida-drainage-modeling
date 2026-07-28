# What does the 12-value monthly line in the DRAINMOD drainage section mean?
#
# Controlled experiment. The CDP project is copied twice into a scratch folder.
# One copy is left alone. In the other, ONLY that line changes, and only for
# June to September. Everything else -- soil, weather, crop, geometry, mode --
# is byte for byte identical. Whatever differs in the output is caused by that
# line and nothing else.
#
# Originals under C:\Drainmod7\inputs are never modified.

$ErrorActionPreference = "Stop"
$dm    = "C:\Drainmod7"
$work  = "C:\Drainmod7\_lineTest"
$mac   = "\\Mac\Home\Desktop"

New-Item -ItemType Directory -Force -Path $work, "$work\out_base", "$work\out_test" | Out-Null

# ---- 1. two copies of the project ----------------------------------------
foreach ($tag in @("base","test")) {
  Copy-Item "$dm\inputs\CDP.gen" "$work\CDP_$tag.gen" -Force
  Copy-Item "$dm\inputs\CDP.prj" "$work\CDP_$tag.prj" -Force
}

# ---- 2. point each .prj at its own .gen and its own output folder ---------
foreach ($tag in @("base","test")) {
  $p = Get-Content "$work\CDP_$tag.prj"
  $p = $p -replace '(?i)^Hydrology=.*', "Hydrology=$work\CDP_$tag.gen"
  $p = $p -replace '(?i)^Outpath=.*',   "Outpath=$work\out_$tag"
  $p = $p -replace '(?i)^OutputFolder=.*', "OutputFolder=$work\out_$tag"
  Set-Content "$work\CDP_$tag.prj" $p -Encoding ASCII
}

# ---- 3. modify ONLY the monthly line, in the test copy -------------------
# The line sits inside the drainage section and is twelve 5-character fields:
#   " 1120 1120 1120 ..."
# June through September become " 1030". Column widths are preserved exactly,
# because the reader is fixed-format Fortran.
$g = Get-Content "$work\CDP_test.gen"
$hit = -1
for ($i = 0; $i -lt $g.Count; $i++) {
  if ($g[$i] -match '^(\s*1120){12}\s*$') { $hit = $i; break }
}
if ($hit -lt 0) { throw "monthly line not found -- inspect CDP.gen by hand" }

$orig = $g[$hit]
$f = 0..11 | ForEach-Object { $orig.Substring($_ * 5, 5) }
foreach ($m in 5,6,7,8) { $f[$m] = " 1030" }     # zero-based: Jun Jul Aug Sep
$g[$hit] = ($f -join "")
Set-Content "$work\CDP_test.gen" $g -Encoding ASCII

Write-Host "monthly line, line $($hit+1) of CDP.gen"
Write-Host "  base: $orig"
Write-Host "  test: $($g[$hit])"

# ---- 4. run both ----------------------------------------------------------
Push-Location $dm
foreach ($tag in @("base","test")) {
  Write-Host "`nrunning $tag ..."
  & "$dm\DMHYDRO.exe" "$work\CDP_$tag.prj" 2>&1 | Tee-Object -Variable log | Out-Null
  $log | Select-Object -Last 6 | ForEach-Object { Write-Host "   $_" }
}
Pop-Location

# ---- 5. report and ship the outputs back ---------------------------------
Write-Host "`noutputs:"
foreach ($tag in @("base","test")) {
  Get-ChildItem "$work\out_$tag" -File -ErrorAction SilentlyContinue |
    ForEach-Object { Write-Host ("   {0,-6} {1,10}  {2}" -f $tag, $_.Length, $_.Name) }
}

New-Item -ItemType Directory -Force -Path "$mac\dm_linetest" | Out-Null
Copy-Item "$work\CDP_base.gen","$work\CDP_test.gen" "$mac\dm_linetest\" -Force
foreach ($tag in @("base","test")) {
  Get-ChildItem "$work\out_$tag" -File -ErrorAction SilentlyContinue | ForEach-Object {
    Copy-Item $_.FullName "$mac\dm_linetest\$($tag)_$($_.Name)" -Force
  }
}
Write-Host "`ncopied to $mac\dm_linetest"
