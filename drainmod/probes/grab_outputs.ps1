# Collect the two runs' outputs and show how the output/printout control is set.
$dm  = "C:\Drainmod7"
$mac = "\\Mac\Home\Desktop\dm_linetest"
New-Item -ItemType Directory -Force -Path $mac | Out-Null

Write-Host "=== every CDP_base / CDP_test file DRAINMOD wrote ==="
Get-ChildItem "$dm\OUTPUTS" -File -Filter "CDP_*" |
  Sort-Object Name | ForEach-Object {
    Write-Host ("   {0,10}  {1}" -f $_.Length, $_.Name)
    Copy-Item $_.FullName $mac -Force
  }

Write-Host "`n=== printout and input control line, which sets output detail ==="
foreach ($tag in @("base","test")) {
  $g = Get-Content "$dm\_lineTest\CDP_$tag.gen"
  $i = ($g | Select-String "Printout and Input Control").LineNumber
  Write-Host "   CDP_$tag.gen line $($i+1): '$($g[$i])'"
}

Write-Host "`n=== the drainage section of both, side by side ==="
foreach ($tag in @("base","test")) {
  $g = Get-Content "$dm\_lineTest\CDP_$tag.gen"
  $i = ($g | Select-String "Drainage System Design").LineNumber
  Write-Host "   --- $tag ---"
  $g[($i-1)..($i+6)] | ForEach-Object { Write-Host "     $_" }
}

Copy-Item "$dm\_lineTest\CDP_base.gen","$dm\_lineTest\CDP_test.gen",
          "$dm\_lineTest\CDP_base.prj" $mac -Force -ErrorAction SilentlyContinue
Write-Host "`ncopied to $mac"
