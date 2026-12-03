param()
$ErrorActionPreference = 'Stop'

function Find-Sub {
  param([byte[]]$hay, [byte[]]$needle, [int]$start)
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

function Replace-Bytes {
  param([byte[]]$bytes, [byte[]]$from, [byte[]]$to)
  $idx = 0
  while ($true) {
    $pos = Find-Sub -hay $bytes -needle $from -start $idx
    if ($pos -lt 0) { break }
    for ($j = 0; $j -lt $to.Length; $j++) { $bytes[$pos + $j] = $to[$j] }
    $idx = $pos + $to.Length
  }
}

function Mojibake([string]$text) {
  # given correct text, produce the double-mojibake bytes as they exist in files
  $utf8 = [System.Text.Encoding]::UTF8
  $l1 = [System.Text.Encoding]::GetEncoding('ISO-8859-1')
  return $utf8.GetBytes($l1.GetString($utf8.GetBytes($text)))
}

$utf8 = [System.Text.Encoding]::UTF8

# map: what we see in editor (UTF-8 text of mojibake) -> actual bytes on disk
# The files were double-encoded: emoji -> latin1 chars -> UTF8 bytes written -> read back latin1 -> UTF8 again...
# Simplest: find text like 'Ã°Å¸âÂ¦' (UTF-8 text of mojibake) and replace with correct UTF-8 emoji bytes.

function Text-Bytes([string]$s) { return $utf8.GetBytes($s) }

# build search patterns from what grep showed: e.g. 'Ã°Å¸âÂ¦' etc.
# Instead of enumerating, decode the double-mojibake generically:
# Algorithm: for each emoji E (with optional VS16), correct bytes B = utf8(E).
# In file, B appears as utf8(latin1(B)) possibly double-applied. Try single and double.

$emojisText = @(
  [char]::ConvertFromUtf32(0x1F4E6),   # package
  [char]::ConvertFromUtf32(0x1F9FE),   # receipt
  [string][char]0x26A0,                # warning (VS handled separately)
  [string][char]0xFE0F,                # VS16 standalone pass
  [char]::ConvertFromUtf32(0x1F4B0),   # moneybag
  [char]::ConvertFromUtf32(0x1F6D2),   # cart
  [char]::ConvertFromUtf32(0x1F4E5),   # inbox
  [string][char]0x2795,                # heavy plus
  [char]::ConvertFromUtf32(0x1F4CA),   # chart
  [char]::ConvertFromUtf32(0x1F4CB),   # clipboard
  [char]::ConvertFromUtf32(0x1F50D),   # magnifier
  [string][char]0x270F,                # pencil
  [char]::ConvertFromUtf32(0x1F5D1),   # wastebasket
  [string][char]0x2715,                # x mark
  [string][char]0x2705,                # check
  [char]::ConvertFromUtf32(0x1F4DD)    # memo
)

$files = 'home.html', 'stock_in.html', 'inventory.html'
foreach ($f in $files) {
  $bytes = [System.IO.File]::ReadAllBytes((Join-Path (Get-Location) $f))
  foreach ($e in $emojisText) {
    $good = $utf8.GetBytes($e)
    # single mojibake
    $m1 = $utf8.GetBytes([System.Text.Encoding]::GetEncoding('ISO-8859-1').GetString($good))
    # double mojibake
    $m2 = $utf8.GetBytes([System.Text.Encoding]::GetEncoding('ISO-8859-1').GetString($m1))
    Replace-Bytes -bytes $bytes -from $m2 -to $good
    Replace-Bytes -bytes $bytes -from $m1 -to $good
  }
  [System.IO.File]::WriteAllBytes((Join-Path (Get-Location) $f), $bytes)
}
Write-Output 'restored'
