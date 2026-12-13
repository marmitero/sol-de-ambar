@echo off
setlocal
cd /d "%~dp0"
set "PKG=SolDeAmbar-0.4.2-Windows.zip"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $o=[IO.File]::Create((Join-Path (Get-Location) $env:PKG)); try { foreach($i in 0..13){ $p='dist/SolDeAmbar.zip.part'+$i.ToString('00'); $a=[IO.File]::OpenRead((Resolve-Path $p).Path); try {$a.CopyTo($o)} finally {$a.Dispose()} } } finally {$o.Dispose()}; if((Get-FileHash $env:PKG -Algorithm SHA256).Hash -ne (Get-Content SHA256SUMS).Split(' ')[0]){throw 'ZIP incompleto ou alterado'}; Expand-Archive $env:PKG -DestinationPath 'Windows' -Force"
if errorlevel 1 (
 echo Falha ao montar o jogo. Confira a pasta dist e o arquivo SHA256SUMS.
 pause
 exit /b 1
)
start "" "Windows\SolDeAmbar\Jogar.bat"
