# Restore double-mojibake emojis: mojibake bytes = UTF8(latin1_decode(emoji_bytes))
$ErrorActionPreference = 'Stop'
$l1 = [System.Text.Encoding]::GetEncoding('ISO-8859-1')
$utf8 = [System.Text.Encoding]::UTF8

# emojis used across the three pages (single codepoints or with variation selector)
$emojis = @(0x1F4E6, 0x1F9FE, 0x26A0, 0xFE0F, 0x1F4B0, 0x1F6D2, 0x1F4E5, 0x2795, 0x1F4CA, 0x1F4CB, 0x1F50D, 0x270F, 0x1F5D1, 0x2715, 0x2705, 0x1F4DD)

$files = 'home.html', 'stock_in.html', 'inventory.html'
foreach ($f in $files) {
  $bytes = [System.IO.File]::ReadAllBytes((Join-Path (Get-Location) $f))
  $changed = $false
  foreach ($code in $emojis) {
    $emoji = [char][int]($code -band 0xFFFF)
    # correct UTF-8 bytes of the emoji
    $good = $utf8.GetBytes($emoji)
    # mojibake: each good byte interpreted as latin1 char, re-encoded as UTF-8
    $mojiBytes = $utf8.GetBytes($l1.GetString($good))
    $idx = 0
    while ($true) {
      $pos = Find-Sub $bytes $mojiBytes $idx
      if ($pos -lt 0) { break }
      for ($j = 0; $j -lt $good.Length; $j++) { $bytes[$pos + $j] = $good[$j] }
      $idx = $pos + $good.Length
      $changed = $true
    }
  }
  if ($changed) {
    [System.IO.File]::WriteAllBytes((Join-Path (Get-Location) $f), $bytes)
  }
}
Write-Output 'emojis restored'

([byte[]]$hay, [byte[]]$needle, [int]$start) {
  $max = $hay.Length - $needle.Length
  for ($i = $start; $i -le $max; $i++) {
    $ok = $true
    for ($j = 0; $j -lt $needle.Length; $j++) {
      if ($hay[$i + $j] -ne $needle[$j]) { $ok = $false; break }
    }
    if ($ok) { return $i }
  }
  return -1
}
