$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$dir = New-Item -ItemType Directory -Force public/robot
Add-Type -AssemblyName System.Speech
$voice = New-Object System.Speech.Synthesis.SpeechSynthesizer
$voice.SelectVoice('Microsoft David Desktop')
$source = [guid]::NewGuid().ToString()
Register-ObjectEvent -InputObject $voice -EventName VisemeReached -SourceIdentifier $source
$words = [guid]::NewGuid().ToString()
Register-ObjectEvent -InputObject $voice -EventName SpeakProgress -SourceIdentifier $words
try {
  Import-Csv ../zeilen.csv -Delimiter ';' -Encoding utf8 | Where-Object id -Match '^S1-[0-9][0-9]$' | ForEach-Object {
    $id = $_.id
    $voice.SetOutputToWaveFile((Join-Path $dir "$id.wav"))
    $text = ($_.text -replace '\([^)]*\) *','' -replace 'V-1','V one')
    $voice.Speak($text)
    $voice.SetOutputToNull()
    $events = Get-Event -SourceIdentifier $source
    $events | ForEach-Object {
      $e = $_.SourceEventArgs
      '{0} {1} {2}' -f [int]$e.AudioPosition.TotalMilliseconds, [int]$e.Duration.TotalMilliseconds, $e.Viseme
    } | Set-Content -Encoding ascii (Join-Path $dir "$id.txt")
    $events | Remove-Event
    $spoken = Get-Event -SourceIdentifier $words
    $spoken | ForEach-Object {
      $e = $_.SourceEventArgs
      '{0} {1}' -f [int]$e.AudioPosition.TotalMilliseconds, $e.Text
    } | Set-Content -Encoding ascii (Join-Path $dir "$id.words")
    $spoken | Remove-Event
  }
  $voice.SetOutputToWaveFile((Join-Path $dir "S1-X2.wav"))
  $voice.Speak('Oof!')
  $voice.SetOutputToNull()
} finally {
  Unregister-Event -SourceIdentifier $source
  Unregister-Event -SourceIdentifier $words
  $voice.Dispose()
}
python robot.py
if ($LASTEXITCODE) { throw "Fehler beim Erstellen der Testspur" }
python szene1.py
if ($LASTEXITCODE) { throw "Fehler beim Erstellen der Tonspur" }
