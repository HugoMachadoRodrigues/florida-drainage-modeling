# The weir schedule lives in the crop file. Prove it.
#
# Same project, same soil, same weather, same geometry. The only thing that
# changes is the *** Weir Control *** block inside the .CIN:
#
#   FREE  flag 1, weir held at 150 cm all year (clamps to the 100 cm drain)
#   CTRL  flag 2, weir raised to 30 cm from May through August
#
# If the daily series differ, the crop file is where controlled drainage is
# configured, and the .GEN drainage line is not.

$ErrorActionPreference = "Continue"
$v6 = "C:\DrainMod"; $mac = "\\Mac\Home\Desktop"; $work = "$v6\_cinTest"
Remove-Item $work -Recurse -Force -EA SilentlyContinue
New-Item -ItemType Directory -Force -Path $work, "$mac\dm_cin_test" | Out-Null

function Fix($f) {
  (Get-Content $f) -replace [regex]::Escape("C:\Program Files\"), "$v6\" |
    ForEach-Object { $_.TrimEnd() } | Set-Content $f -Encoding ASCII
}

# ---- build the two crop files ------------------------------------------
function Make-Cin($name, $flag, $sched) {
  $dst = "$work\$name.cin"
  Copy-Item "$v6\crops\Corn130.cin" $dst -Force
  $c = Get-Content $dst
  $i = ($c | Select-String "Weir Control").LineNumber      # 0-based index of next line
  $c[$i]   = " $flag"
  $c[$i+1] = $sched
  Set-Content $dst $c -Encoding ASCII
  Write-Host "   $name  flag=$flag"
  Write-Host "            $sched"
  $dst
}
$free = Make-Cin "W_free" 1 ((1..12 | ForEach-Object { " 1150" }) -join "")
$ctrl = Make-Cin "W_ctrl" 2 (@(" 1150"," 1150"," 1150"," 1150"," 1030"," 1030"," 1030"," 1030"," 1150"," 1150"," 1150"," 1150") -join "")

# ---- run the same project against each ----------------------------------
function Run($tag, $cin) {
  $out = "$work\$tag"; New-Item -ItemType Directory -Force -Path $out | Out-Null
  $gen = "$work\$tag.gen"; $prj = "$work\$tag.prj"
  Copy-Item "$v6\inputs\CDP.gen" $gen -Force
  Copy-Item "$v6\inputs\CDP.prj" $prj -Force
  Fix $gen; Fix $prj

  $g = Get-Content $gen
  $i = ($g | Select-String "Printout and Input Control").LineNumber
  if ($i) { $g[$i] = " 1 100 $out" }
  Set-Content $gen $g -Encoding ASCII

  $p = Get-Content $prj
  $p = $p -replace '(?i)^Hydrology=.*', "Hydrology=$gen"
  $p = $p -replace '(?i)^Crop1=.*',     "Crop1=$cin"
  Set-Content $prj $p -Encoding ASCII

  Push-Location $v6
  & "$v6\DMHYDRO.exe" $prj 2>&1 | Select-Object -Last 3 | ForEach-Object { Write-Host "      $_" }
  Pop-Location

  $o = Get-ChildItem $out -Filter "*.OUT" -File -EA SilentlyContinue | Select-Object -First 1
  if ($o) {
    $t = Get-Content $o.FullName
    ($t | Select-String "INWEIR") | ForEach-Object { Write-Host "      $($_.Line.Trim())" }
    ($t | Select-String "WEIR DEPTH") | ForEach-Object { Write-Host "      $($_.Line.Trim())" }
  }
  Get-ChildItem $out -File -EA SilentlyContinue | ForEach-Object {
    Copy-Item $_.FullName "$mac\dm_cin_test\$tag`_$($_.Name)" -Force }
}

Write-Host "`n=== FREE ==="; Run "FREE" $free
Write-Host "`n=== CTRL ==="; Run "CTRL" $ctrl

Write-Host "`n=== saidas ==="
Get-ChildItem "$mac\dm_cin_test" -File | Where-Object { $_.Name -match "DAY|YR" } |
  ForEach-Object { Write-Host ("   {0,9}  {1}" -f $_.Length, $_.Name) }
