# Cai bo skill trong thu muc skills/ vao Antigravity.
# Chay tu repo root: powershell -ExecutionPolicy Bypass -File skills/install.ps1
# Copy moi thu muc co SKILL.md vao $env:USERPROFILE\.gemini\config\skills\<ten-skill>.
$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = Join-Path $env:USERPROFILE ".gemini\config\skills"
New-Item -ItemType Directory -Force -Path $dest | Out-Null

$count = 0
Get-ChildItem -Directory $src | Where-Object { Test-Path (Join-Path $_.FullName "SKILL.md") } | ForEach-Object {
  $target = Join-Path $dest $_.Name
  if (Test-Path $target) { Remove-Item -Recurse -Force $target }
  Copy-Item -Recurse $_.FullName $target
  Write-Host "OK $($_.Name)"
  $count++
}

Write-Host "Xong: $count skill -> $dest"
Write-Host "Mo lai Antigravity de nap skill."
