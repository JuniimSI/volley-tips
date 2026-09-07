# Gera icon-192.png, icon-512.png e icon-maskable-512.png
# Design: prancheta com mini-quadra + bola de vôlei sobreposta, fundo escuro em degradê.
Add-Type -AssemblyName System.Drawing

function New-RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = $r * 2
  $p.AddArc($x, $y, $d, $d, 180, 90)
  $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
  $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $p.CloseFigure()
  return $p
}

function Draw-Icon([int]$size, [bool]$maskable, [string]$out) {
  $bmp = New-Object System.Drawing.Bitmap($size, $size)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

  $s = $size / 512.0
  $g.ScaleTransform($s, $s)

  # fundo (sempre ocupa o quadrado todo)
  $rect = New-Object System.Drawing.RectangleF(0, 0, 512, 512)
  $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $rect,
    [System.Drawing.Color]::FromArgb(255, 28, 42, 56),
    [System.Drawing.Color]::FromArgb(255, 12, 18, 25), 55.0)
  $g.FillRectangle($bg, 0, 0, 512, 512)
  $bg.Dispose()

  # zona segura do maskable: encolhe a arte 80% para o centro
  if ($maskable) {
    $g.TranslateTransform(51.2, 51.2)
    $g.ScaleTransform(0.8, 0.8)
  }

  $board   = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 234, 240, 245))
  $shadow  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(90, 0, 0, 0))
  $clipCol = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 49, 64, 79))
  $court   = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 23, 105, 127))
  $ballCol = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 242, 194, 48))
  $white4  = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 6)
  $seam    = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 19, 28, 38), 11)
  $seam.StartCap = 'Round'; $seam.EndCap = 'Round'
  $dotY    = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 242, 194, 48))
  $dotW    = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)

  # ------- prancheta -------
  $pSh = New-RoundRect 224 106 200 280 22
  $g.FillPath($shadow, $pSh); $pSh.Dispose()
  $pBd = New-RoundRect 216 96 200 280 22
  $g.FillPath($board, $pBd); $pBd.Dispose()
  # garra da prancheta
  $pCl = New-RoundRect 281 72 70 48 12
  $g.FillPath($clipCol, $pCl); $pCl.Dispose()
  $g.FillEllipse($board, 306, 84, 20, 20)

  # mini-quadra desenhada na prancheta
  $g.FillRectangle($court, 240, 150, 152, 196)
  $g.DrawRectangle($white4, 240, 150, 152, 196)
  $g.DrawLine($white4, 240, 248, 392, 248)
  $g.FillEllipse($dotW, 337, 182, 26, 26)
  $g.FillEllipse($dotY, 272, 287, 26, 26)

  # ------- bola de vôlei -------
  $cx = 185.0; $cy = 330.0; $r = 138.0
  $g.FillEllipse($shadow, $cx - $r + 10, $cy - $r + 14, $r * 2, $r * 2)
  $g.FillEllipse($ballCol, $cx - $r, $cy - $r, $r * 2, $r * 2)

  # gomos: mesma curva rotacionada 3x em 120°, recortada ao círculo
  $ballPath = New-Object System.Drawing.Drawing2D.GraphicsPath
  $ballPath.AddEllipse($cx - $r, $cy - $r, $r * 2, $r * 2)
  $g.SetClip($ballPath)
  $st = $g.Save()
  for ($i = 0; $i -lt 3; $i++) {
    $g.TranslateTransform($cx, $cy)
    $g.RotateTransform(120.0 * $i)
    $g.DrawBezier($seam,
      (New-Object System.Drawing.PointF(0, 0)),
      (New-Object System.Drawing.PointF(-10, -60)),
      (New-Object System.Drawing.PointF(60, -105)),
      (New-Object System.Drawing.PointF(120, -68)))
    $g.Restore($st); $st = $g.Save()
  }
  $g.Restore($st)
  $g.ResetClip()
  $g.DrawEllipse($seam, $cx - $r + 5.5, $cy - $r + 5.5, ($r - 5.5) * 2, ($r - 5.5) * 2)
  $ballPath.Dispose()

  foreach ($o in @($board, $shadow, $clipCol, $court, $ballCol, $white4, $seam, $dotY, $dotW)) { $o.Dispose() }
  $g.Dispose()
  $bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  Write-Host "ok: $out"
}

$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
Draw-Icon 512 $false (Join-Path $dir 'icon-512.png')
Draw-Icon 192 $false (Join-Path $dir 'icon-192.png')
Draw-Icon 512 $true  (Join-Path $dir 'icon-maskable-512.png')
