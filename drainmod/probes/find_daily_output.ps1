# Which setting makes DRAINMOD write a daily series, and does the weir engage?
#
# Two questions in one sweep:
#   1. The .GEN "Printout and Input Control" line begins with a flag (3 in CDP,
#      1 in Case01). Sweep it and see which value produces a daily file.
#   2. Case01.prj carries [Analysis] Output=0, which CDP.prj lacks. Try adding it.
#
# Every variant is a fresh copy. Originals are never touched.

$ErrorActionPreference = "Stop"
$dm = "C:\Drainmod7"; $work = "C:\Drainmod7\_dailyTest"; $mac = "\\Mac\Home\Desktop"
Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $work, "$work\out" | Out-Null

function Run-Variant($tag, $flag, $addAnalysis, $weir) {
  $gen = "$work\V$tag.gen"; $prj = "$work\V$tag.prj"
  Copy-Item "$dm\inputs\CDP.gen" $gen -Force
  Copy-Item "$dm\inputs\CDP.prj" $prj -Force

  $g = Get-Content $gen
  # printout control line follows the section header
  $i = ($g | Select-String "Printout and Input Control").LineNumber
  $g[$i] = $g[$i] -replace '^\s*\d+', (" " + $flag)
  $g[$i] = $g[$i] -replace 'C:\\Drainmod7\\OUTPUTS', "$work\out"
  # optionally raise the weir Jun-Sep
  if ($weir) {
    for ($k = 0; $k -lt $g.Count; $k++) {
      if ($g[$k] -match '^(\s*1120){12}\s*$') {
        $f = 0..11 | ForEach-Object { $g[$k].Substring($_*5,5) }
        foreach ($m in 5,6,7,8) { $f[$m] = " 1030" }
        $g[$k] = ($f -join ""); break
      }
    }
  }
  Set-Content $gen $g -Encoding ASCII

  $p = Get-Content $prj
  $p = $p -replace '(?i)^Hydrology=.*', "Hydrology=$gen"
  if ($addAnalysis) { $p += @("", "[Analysis]", "Output=1") }
  Set-Content $prj $p -Encoding ASCII

  $before = @(Get-ChildItem "$work\out" -File -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
  Push-Location $dm
  & "$dm\DMHYDRO.exe" $prj 2>&1 | Out-Null
  Pop-Location
  $after = Get-ChildItem "$work\out" -File -ErrorAction SilentlyContinue
  $new = $after | Where-Object { $before -notcontains $_.Name }
  $ext = ($new | ForEach-Object { $_.Extension }) -join " "
  $big = ($new | Sort-Object Length -Descending | Select-Object -First 1)
  Write-Host ("  flag={0}  Analysis={1,-5} weir={2,-5} -> {3,-32} maior: {4} ({5} bytes)" -f `
     $flag, $addAnalysis, [bool]$weir, $ext, $big.Name, $big.Length)
  Get-ChildItem "$work\out" -File | ForEach-Object { Rename-Item $_.FullName "V$tag`_$($_.Name)" -ErrorAction SilentlyContinue }
}

Write-Host "=== varrendo o flag de impressao ==="
$t = 0
foreach ($flag in 1,2,3,4,5,6) { $t++; Run-Variant "F$flag" $flag $false $false }

Write-Host "`n=== com [Analysis] Output=1 no .prj ==="
Run-Variant "A3" 3 $true $false

Write-Host "`n=== o melhor flag, com e sem vertedouro elevado ==="
Run-Variant "W0" 4 $false $false
Run-Variant "W1" 4 $false $true

Write-Host "`n=== tudo que foi gerado ==="
Get-ChildItem "$work\out" -File | Sort-Object Length -Descending |
  Select-Object -First 25 | ForEach-Object { Write-Host ("   {0,9}  {1}" -f $_.Length, $_.Name) }

New-Item -ItemType Directory -Force -Path "$mac\dm_daily" | Out-Null
Get-ChildItem "$work\out" -File | Where-Object { $_.Length -gt 20000 } |
  Copy-Item -Destination "$mac\dm_daily" -Force
Get-ChildItem "$work" -Filter "*.gen" | Copy-Item -Destination "$mac\dm_daily" -Force
Write-Host "`ncopiado o que passa de 20 KB para $mac\dm_daily"
