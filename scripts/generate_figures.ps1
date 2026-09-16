$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Drawing

$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$metrics = Join-Path $root "analysis\metrics"
$figures = Join-Path $root "figures"
New-Item -ItemType Directory -Path $metrics, $figures -Force | Out-Null

function Write-RowsCsv {
    param(
        [string]$Name,
        [object[]]$Rows
    )
    $Rows | Export-Csv -LiteralPath (Join-Path $metrics $Name) -NoTypeInformation -Encoding UTF8
}

function New-Chart {
    param([int]$Width = 1200, [int]$Height = 720)
    $bitmap = New-Object System.Drawing.Bitmap($Width, $Height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.Clear([System.Drawing.Color]::White)
    return @($bitmap, $graphics)
}

function Save-Chart {
    param($Bitmap, $Graphics, [string]$Name)
    $Bitmap.Save((Join-Path $figures $Name), [System.Drawing.Imaging.ImageFormat]::Png)
    $Graphics.Dispose()
    $Bitmap.Dispose()
}

function Draw-Label {
    param($Graphics, [string]$Text, [float]$X, [float]$Y, $Font, $Brush)
    $Graphics.DrawString($Text, $Font, $Brush, [System.Drawing.PointF]::new($X, $Y))
}

$fontTitle = New-Object System.Drawing.Font("Arial", 20, [System.Drawing.FontStyle]::Bold)
$fontAxis = New-Object System.Drawing.Font("Arial", 12, [System.Drawing.FontStyle]::Regular)
$fontSmall = New-Object System.Drawing.Font("Arial", 10, [System.Drawing.FontStyle]::Regular)
$fontLegend = New-Object System.Drawing.Font("Arial", 11, [System.Drawing.FontStyle]::Regular)
$black = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(40, 40, 40))
$gridPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(220, 220, 220), 1)
$axisPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(50, 50, 50), 2)
$bluePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(68, 114, 196), 3)
$orangePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(237, 125, 49), 3)
$greenPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(112, 173, 71), 3)
$redPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(192, 0, 0), 2)
$blueBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(68, 114, 196))
$orangeBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(237, 125, 49))
$greenBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(112, 173, 71))
$grayBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(165, 165, 165))
$lightBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(217, 217, 217))

$densityRows = @(
    [pscustomobject]@{ sparsity = 0.0; density = 1.0; int4_w = 0.4042; int4_vsq_w = 0.4251; int8_w = 0.5060 },
    [pscustomobject]@{ sparsity = 0.3; density = 0.7; int4_w = 0.3844; int4_vsq_w = 0.4060; int8_w = 0.4570 },
    [pscustomobject]@{ sparsity = 0.5; density = 0.5; int4_w = 0.3703; int4_vsq_w = 0.3896; int8_w = 0.4108 },
    [pscustomobject]@{ sparsity = 0.7; density = 0.3; int4_w = 0.3548; int4_vsq_w = 0.3716; int8_w = 0.3635 },
    [pscustomobject]@{ sparsity = 0.9; density = 0.1; int4_w = 0.3325; int4_vsq_w = 0.3475; int8_w = 0.3188 },
    [pscustomobject]@{ sparsity = 1.0; density = 0.0; int4_w = 0.3141; int4_vsq_w = 0.3136; int8_w = 0.2982 }
)
Write-RowsCsv "power_vs_density.csv" $densityRows

$parts = New-Chart
$bitmap = $parts[0]; $g = $parts[1]
$left = 120; $right = 1110; $top = 90; $bottom = 600
foreach ($tick in 0..5) {
    $y = $bottom - (($tick / 5.0) * ($bottom - $top))
    $g.DrawLine($gridPen, $left, $y, $right, $y)
    $value = 0.28 + (($tick / 5.0) * 0.25)
    Draw-Label $g ("{0:0.00}" -f $value) 55 ($y - 10) $fontSmall $black
}
$g.DrawLine($axisPen, $left, $top, $left, $bottom)
$g.DrawLine($axisPen, $left, $bottom, $right, $bottom)
$reversed = @($densityRows | Sort-Object density)
$series = @(
    [pscustomobject]@{ Name = "INT4"; Key = "int4_w"; Pen = $bluePen; Brush = $blueBrush },
    [pscustomobject]@{ Name = "INT4_VSQ"; Key = "int4_vsq_w"; Pen = $orangePen; Brush = $orangeBrush },
    [pscustomobject]@{ Name = "INT8"; Key = "int8_w"; Pen = $greenPen; Brush = $greenBrush }
)
foreach ($s in $series) {
    $previous = $null
    foreach ($row in $reversed) {
        $x = $left + (($row.density) * ($right - $left))
        $y = $bottom - ((($row.($s.Key) - 0.28) / 0.25) * ($bottom - $top))
        if ($null -ne $previous) { $g.DrawLine($s.Pen, $previous.X, $previous.Y, $x, $y) }
        $g.FillEllipse($s.Brush, $x - 6, $y - 6, 12, 12)
        $previous = [pscustomobject]@{ X = $x; Y = $y }
    }
}
foreach ($tick in 0..5) {
    $x = $left + (($tick / 5.0) * ($right - $left))
    Draw-Label $g ("{0:0.0}" -f ($tick / 5.0)) ($x - 12) ($bottom + 12) $fontSmall $black
}
Draw-Label $g "Reported power versus density" 120 25 $fontTitle $black
Draw-Label $g "Density" 570 645 $fontAxis $black
Draw-Label $g "Power (W)" 20 320 $fontAxis $black
$legendX = 850
foreach ($s in $series) {
    $g.DrawLine($s.Pen, $legendX, 35, $legendX + 28, 35)
    $g.FillEllipse($s.Brush, $legendX + 8, 29, 12, 12)
    Draw-Label $g $s.Name ($legendX + 38) 26 $fontLegend $black
    $legendX += 115
}
Save-Chart $bitmap $g "power_vs_density.png"

$areaRows = @(
    [pscustomobject]@{ source = "synthesis"; metric = "u_acc"; value = 342114.3646; unit = "um^2"; definition = "hierarchy area" },
    [pscustomobject]@{ source = "synthesis"; metric = "u_buffer"; value = 2331526.5582; unit = "um^2"; definition = "hierarchy area" },
    [pscustomobject]@{ source = "synthesis"; metric = "u_mac"; value = 3946556.8420; unit = "um^2"; definition = "hierarchy area" },
    [pscustomobject]@{ source = "synthesis"; metric = "u_ppu"; value = 891651.0098; unit = "um^2"; definition = "hierarchy area" },
    [pscustomobject]@{ source = "synthesis"; metric = "u_softmax"; value = 1299874.0143; unit = "um^2"; definition = "hierarchy area" },
    [pscustomobject]@{ source = "synthesis"; metric = "residual"; value = 6054.625877; unit = "um^2"; definition = "reported total minus hierarchy sum" },
    [pscustomobject]@{ source = "synthesis"; metric = "reported_total_cell_area"; value = 8817777.414777; unit = "um^2"; definition = "core_syn.area" },
    [pscustomobject]@{ source = "apr"; metric = "u_acc"; value = 350971.3980; unit = "um^2"; definition = "APR hierarchy area" },
    [pscustomobject]@{ source = "apr"; metric = "u_buffer"; value = 2316249.9738; unit = "um^2"; definition = "APR hierarchy area" },
    [pscustomobject]@{ source = "apr"; metric = "u_mac"; value = 3188229.8148; unit = "um^2"; definition = "APR hierarchy area" },
    [pscustomobject]@{ source = "apr"; metric = "u_ppu"; value = 768604.7862; unit = "um^2"; definition = "APR hierarchy area" },
    [pscustomobject]@{ source = "apr"; metric = "u_softmax"; value = 1042855.4016; unit = "um^2"; definition = "APR hierarchy area" },
    [pscustomobject]@{ source = "apr"; metric = "core_area"; value = 11023553.8224; unit = "um^2"; definition = "analyzeFP.rpt" },
    [pscustomobject]@{ source = "apr"; metric = "chip_area"; value = 12114395.8536; unit = "um^2"; definition = "analyzeFP.rpt" }
)
Write-RowsCsv "area_breakdown.csv" $areaRows

$parts = New-Chart
$bitmap = $parts[0]; $g = $parts[1]
$left = 110; $right = 1130; $top = 90; $bottom = 600
$areaBars = @(
    [pscustomobject]@{ Name = "u_acc"; Value = 342114.3646 },
    [pscustomobject]@{ Name = "u_buffer"; Value = 2331526.5582 },
    [pscustomobject]@{ Name = "u_mac"; Value = 3946556.8420 },
    [pscustomobject]@{ Name = "u_ppu"; Value = 891651.0098 },
    [pscustomobject]@{ Name = "u_softmax"; Value = 1299874.0143 },
    [pscustomobject]@{ Name = "residual"; Value = 6054.625877 }
)
for ($tick = 0; $tick -le 4; $tick++) {
    $y = $bottom - (($tick / 4.0) * ($bottom - $top))
    $g.DrawLine($gridPen, $left, $y, $right, $y)
    Draw-Label $g ("{0:0.0}" -f $tick) 63 ($y - 10) $fontSmall $black
}
$g.DrawLine($axisPen, $left, $top, $left, $bottom)
$g.DrawLine($axisPen, $left, $bottom, $right, $bottom)
$barWidth = 105
for ($i = 0; $i -lt $areaBars.Count; $i++) {
    $x = $left + 55 + ($i * 165)
    $height = (($areaBars[$i].Value / 1e6) / 4.0) * ($bottom - $top)
    $y = $bottom - $height
    $brush = if ($i -eq 2) { $orangeBrush } elseif ($i -eq 1) { $greenBrush } else { $blueBrush }
    $g.FillRectangle($brush, $x, $y, $barWidth, $height)
    Draw-Label $g $areaBars[$i].Name ($x + 5) ($bottom + 14) $fontSmall $black
}
Draw-Label $g "Synthesis hierarchy area" 110 25 $fontTitle $black
Draw-Label $g "Area (million um^2)" 465 645 $fontAxis $black
Save-Chart $bitmap $g "area_breakdown.png"

$powerBreakdown = @(
    [pscustomobject]@{ component = "internal"; value_w = 0.3164; source = "Power_analysis.py" },
    [pscustomobject]@{ component = "switching"; value_w = 0.0665; source = "Power_analysis.py" },
    [pscustomobject]@{ component = "leakage"; value_w = 0.0066; source = "Power_analysis.py" },
    [pscustomobject]@{ component = "rounding_residual"; value_w = 0.0001; source = "0.3896 - displayed components" }
)
Write-RowsCsv "power_breakdown.csv" $powerBreakdown

$parts = New-Chart
$bitmap = $parts[0]; $g = $parts[1]
$left = 120; $right = 1110; $top = 90; $bottom = 600
for ($tick = 0; $tick -le 4; $tick++) {
    $y = $bottom - (($tick / 4.0) * ($bottom - $top))
    $g.DrawLine($gridPen, $left, $y, $right, $y)
    Draw-Label $g ("{0:0.00}" -f (($tick / 4.0) * 0.32)) 45 ($y - 10) $fontSmall $black
}
$g.DrawLine($axisPen, $left, $top, $left, $bottom)
$g.DrawLine($axisPen, $left, $bottom, $right, $bottom)
$powerBrushes = @($greenBrush, $orangeBrush, $grayBrush, $lightBrush)
for ($i = 0; $i -lt $powerBreakdown.Count; $i++) {
    $x = 175 + ($i * 225)
    $height = ($powerBreakdown[$i].value_w / 0.32) * ($bottom - $top)
    $g.FillRectangle($powerBrushes[$i], $x, $bottom - $height, 130, $height)
    Draw-Label $g $powerBreakdown[$i].component ($x - 5) ($bottom + 14) $fontSmall $black
}
Draw-Label $g "Reported power composition (total 0.3896 W)" 120 25 $fontTitle $black
Draw-Label $g "Power (W)" 28 320 $fontAxis $black
Save-Chart $bitmap $g "power_breakdown.png"

$functionalRows = @(
    [pscustomobject]@{ mode = "INT4"; log = "06_POST/run_06_int4.log"; clock_period_ns = 6.25; frequency_mhz = 160.0; mac_cycles = 4103; simulation_time_ps = 26739063; softmax_errors = 7; reference_nonzero = 4289; error_rate_percent = 0.1632; large_errors_ge_2 = 4; large_error_limit = ""; notes = "compile errors 0; 8389 warnings" },
    [pscustomobject]@{ mode = "INT4_VSQ"; log = "06_POST/run_06_int4_vsq.log"; clock_period_ns = 6.25; frequency_mhz = 160.0; mac_cycles = 4103; simulation_time_ps = 26739063; softmax_errors = 12; reference_nonzero = 4766; error_rate_percent = 0.2518; large_errors_ge_2 = 9; large_error_limit = ""; notes = "compile errors 0; 8389 warnings" },
    [pscustomobject]@{ mode = "INT8"; log = "06_POST/run_06_int8.log"; clock_period_ns = 6.25; frequency_mhz = 160.0; mac_cycles = 8199; simulation_time_ps = 52339063; softmax_errors = 23; reference_nonzero = ""; error_rate_percent = 0.4681; large_errors_ge_2 = 12; large_error_limit = 20; notes = "compile errors 0; 8389 warnings; source log message conflicts with numeric 0.5% threshold" }
)
Write-RowsCsv "functional_results.csv" $functionalRows

$parts = New-Chart
$bitmap = $parts[0]; $g = $parts[1]
$left = 120; $right = 1110; $top = 90; $bottom = 600
for ($tick = 0; $tick -le 5; $tick++) {
    $y = $bottom - (($tick / 5.0) * ($bottom - $top))
    $g.DrawLine($gridPen, $left, $y, $right, $y)
    Draw-Label $g ("{0:0.1}" -f (($tick / 5.0) * 0.5)) 55 ($y - 10) $fontSmall $black
}
$g.DrawLine($axisPen, $left, $top, $left, $bottom)
$g.DrawLine($axisPen, $left, $bottom, $right, $bottom)
$g.DrawLine($redPen, $left, $bottom - ((0.5 / 0.5) * ($bottom - $top)), $right, $bottom - ((0.5 / 0.5) * ($bottom - $top)))
for ($i = 0; $i -lt $functionalRows.Count; $i++) {
    $x = 240 + ($i * 270)
    $height = ($functionalRows[$i].error_rate_percent / 0.5) * ($bottom - $top)
    $g.FillRectangle($redPen.Brush, $x, $bottom - $height, 150, $height)
    Draw-Label $g $functionalRows[$i].mode ($x + 30) ($bottom + 14) $fontAxis $black
}
Draw-Label $g "Post-layout softmax numeric error rate" 120 25 $fontTitle $black
Draw-Label $g "Error rate (%)" 30 320 $fontAxis $black
Draw-Label $g "0.5% reference" 930 95 $fontSmall $black
Save-Chart $bitmap $g "functional_error_rates.png"

$stageRows = @()
$stageNames = @("MAC", "scale", "bias", "truncate", "quantize", "softmax")
$stageValues = @{
    "INT4" = @(4103, 1, 2, 3, 87, 152)
    "INT4_VSQ" = @(4103, 1, 2, 3, 87, 152)
    "INT8" = @(8199, 1, 2, 3, 87, 152)
}
foreach ($mode in @("INT4", "INT4_VSQ", "INT8")) {
    for ($i = 0; $i -lt $stageNames.Count; $i++) {
        $value = $stageValues[$mode][$i]
        $stageRows += [pscustomobject]@{
            mode = $mode
            stage = $stageNames[$i]
            clock_period_ns = 6.25
            frequency_mhz = 160.0
            cycles = $value
            duration_ns = $value * 6.25
        }
    }
}
Write-RowsCsv "stage_cycles.csv" $stageRows

$parts = New-Chart
$bitmap = $parts[0]; $g = $parts[1]
$left = 120; $right = 1110; $top = 100; $bottom = 600
for ($tick = 0; $tick -le 4; $tick++) {
    $y = $bottom - (($tick / 4.0) * ($bottom - $top))
    $g.DrawLine($gridPen, $left, $y, $right, $y)
    $label = if ($tick -eq 0) { "1" } else { "10^$tick" }
    Draw-Label $g $label 65 ($y - 10) $fontSmall $black
}
$g.DrawLine($axisPen, $left, $top, $left, $bottom)
$g.DrawLine($axisPen, $left, $bottom, $right, $bottom)
$modeColors = @{ "INT4" = $blueBrush; "INT4_VSQ" = $orangeBrush; "INT8" = $greenBrush }
$modeOffset = @{ "INT4" = -38; "INT4_VSQ" = 0; "INT8" = 38 }
for ($stageIndex = 0; $stageIndex -lt $stageNames.Count; $stageIndex++) {
    $baseX = 180 + ($stageIndex * 150)
    foreach ($mode in @("INT4", "INT4_VSQ", "INT8")) {
        $value = $stageValues[$mode][$stageIndex]
        $logValue = [math]::Log10($value)
        $height = ($logValue / 4.0) * ($bottom - $top)
        $x = $baseX + $modeOffset[$mode]
        $g.FillRectangle($modeColors[$mode], $x, $bottom - $height, 32, $height)
    }
    Draw-Label $g $stageNames[$stageIndex] ($baseX - 22) ($bottom + 14) $fontSmall $black
}
Draw-Label $g "Clock 6.25 ns (160 MHz) and stage cycles" 120 25 $fontTitle $black
Draw-Label $g "Cycles (log scale)" 35 320 $fontAxis $black
$legendX = 850
foreach ($mode in @("INT4", "INT4_VSQ", "INT8")) {
    $g.FillRectangle($modeColors[$mode], $legendX, 50, 25, 16)
    Draw-Label $g $mode ($legendX + 33) 48 $fontLegend $black
    $legendX += 115
}
Save-Chart $bitmap $g "clock_rate_stage_cycles.png"

Write-Output "Generated CSV metrics and PNG figures under $root"

