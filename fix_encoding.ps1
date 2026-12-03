$enc = [System.Text.Encoding]::UTF8
$files = 'home.html','stock_in.html','inventory.html'
# Build mojibake patterns from char codes only (file must stay pure ASCII)
$EM  = [string][char]0x2014
$CP  = [string][char]0x00A9
$MUL = [string][char]0x00D7
$B1  = [string][char]0x20B1
# mojibake byte sequences for em dash: C3 A2 E2 82 AC E2 80 9D read as latin1 -> Ã¢â‚¬Â
$M1 = [string][char]0xC3 + [char]0xA2 + [char]0xE2 + [char]0x82 + [char]0xAC + [char]0xE2 + [char]0x80 + [char]0x9D
$M2 = [string][char]0xC3 + [char]0xA2 + [char]0xE2 + [char]0x82 + [char]0xAC + [char]0xE2 + [char]0x80 + [char]0x9C
$M3 = [string][char]0xC3 + [char]0xA2 + [char]0xE2 + [char]0x82 + [char]0xAC + [char]0xE2 + [char]0x80 + [char]0x9A
# copyright mojibake: C3 82 C2 A9 -> Ã‚Â©
$M4 = [string][char]0xC3 + [char]0x82 + [char]0xC2 + [char]0xA9
# multiplication sign mojibake: C3 83 E2 80 94 -> Ãƒâ€”
$M5 = [string][char]0xC3 + [char]0x83 + [char]0xE2 + [char]0x80 + [char]0x94
foreach ($f in $files) {
  $bytes = [System.IO.File]::ReadAllBytes((Join-Path (Get-Location) $f))
  # Latin-1 decode the raw bytes to expose the mojibake characters, then fix them
  $c = [System.Text.Encoding]::GetEncoding('ISO-8859-1').GetString($bytes)
  $c = $c.Replace($M1, $EM).Replace($M2, $EM).Replace($M3, $EM)
  $c = $c.Replace($M4, $CP).Replace($M5, $MUL)
  $c = $c.Replace('supplie' + $B1, 'suppliers')
  # any remaining lone broken em-dash prefix
  $c = $c -replace [regex]::Escape($M1), $EM
  $c = $c -replace [regex]::Escape($M2), $EM
  $c = $c -replace [regex]::Escape($M3), $EM
  $c = $c -replace [regex]::Escape([string][char]0xC3 + [char]0xA2), $EM
  [System.IO.File]::WriteAllText((Join-Path (Get-Location) $f), $c, (New-Object System.Text.UTF8Encoding $false))
}
Write-Output 'fixed'
