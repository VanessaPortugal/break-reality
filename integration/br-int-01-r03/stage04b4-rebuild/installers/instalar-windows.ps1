param([string]$Destino = (Join-Path ([Environment]::GetFolderPath("MyDocuments")) "PLAY VOLTAGE\BREAK REALITY\Stage04B4"))
$ErrorActionPreference = "Stop"
$Nome = "BREAK_REALITY_STAGE04B4_RECONSTRUCAO_INTEGRAL.rbxlx"
$Esperado = "3dc96c16ccdc9296e12b8f2ebd2d3e1a0fce8ff291d013671e5ff266e9f225e6"
$Origem = Join-Path (Split-Path $PSScriptRoot -Parent) $Nome
if ((Get-FileHash -Algorithm SHA256 -LiteralPath $Origem).Hash.ToLowerInvariant() -ne $Esperado) { throw "SHA256 invalido" }
New-Item -ItemType Directory -Path $Destino -Force | Out-Null
$Alvo = Join-Path $Destino $Nome
if (Test-Path -LiteralPath $Alvo) {
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $Alvo).Hash.ToLowerInvariant() -ne $Esperado) { throw "Destino existente diferente; preservado." }
} else { [System.IO.File]::Copy($Origem,$Alvo,$false) }
Write-Output "Arquivo instalado e verificado: $Alvo"
Write-Output "Abra no Roblox Studio. Nenhuma importacao adicional necessaria."
