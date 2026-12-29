# Gera a versão online (docs/app), servida pelo GitHub Pages em
# https://matheusmerlim1.github.io/ludoteca-boardgames/app/
#
# Rode depois de subir a versão no pubspec.yaml, e faça commit de docs/app. O
# publicar-versao.ps1 (o do APK) lembra disso.

$ErrorActionPreference = 'Stop'
$raiz = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$flutter = if (Get-Command flutter -ErrorAction SilentlyContinue) { 'flutter' } else { 'C:\src\flutter\bin\flutter.bat' }

$linha = Select-String -Path (Join-Path $raiz 'ludoteca\pubspec.yaml') -Pattern '^version:\s*(\S+)' | Select-Object -First 1
if (-not $linha) { throw 'Não achei a linha version: no pubspec.yaml' }
$versao = $linha.Matches[0].Groups[1].Value.Split('+')[0]

# O Flutter tropeça no acento do caminho ("Informação"): compila por uma letra
# de unidade temporária, como no build do APK.
$letra = 'W:'
subst $letra $raiz
if ($LASTEXITCODE -ne 0) { throw "A letra $letra já está em uso." }
Push-Location "$letra\ludoteca"
try {
    & $flutter build web --release --base-href /ludoteca-boardgames/app/ "--dart-define=VERSAO=$versao"
    if ($LASTEXITCODE -ne 0) { throw 'O build da página falhou.' }
} finally { Pop-Location; subst $letra /D }

$origem = Join-Path $raiz 'ludoteca\build\web'
$destino = Join-Path $raiz 'docs\app'

# O canvaskit (40 MB) vem do CDN do Google, e o service worker do Flutter foi
# aposentado: os dois ficariam só pesando no repositório. /MIR tira do destino
# o que não existe mais na origem.
robocopy $origem $destino /MIR /XD canvaskit /XF flutter_service_worker.js .last_build_id /NFL /NDL /NJH /NJS | Out-Null
if ($LASTEXITCODE -ge 8) { throw 'Não consegui copiar a página para docs/app.' }

# O GitHub Pages guarda cada arquivo por 10 minutos: o ?v= muda a cada geração
# para a versão nova aparecer na hora.
$v = "$versao-" + (Get-Date -Format 'yyyyMMddHHmm')
$utf8 = New-Object System.Text.UTF8Encoding($false)
function Trocar($arquivo, $de, $para) {
    $caminho = Join-Path $destino $arquivo
    $texto = [IO.File]::ReadAllText($caminho)
    if (-not $texto.Contains($de)) { throw "Não achei '$de' em $arquivo (o Flutter mudou?)." }
    [IO.File]::WriteAllText($caminho, $texto.Replace($de, $para), $utf8)
}
Trocar 'index.html' 'VERSAO_DA_PAGINA' $v
Trocar 'flutter_bootstrap.js' '"mainJsPath":"main.dart.js"' "`"mainJsPath`":`"main.dart.js?v=$v`""
$boot = Join-Path $destino 'flutter_bootstrap.js'
$texto = [IO.File]::ReadAllText($boot)
$semSw = [regex]::Replace($texto, '(?s)_flutter\.loader\.load\(\{\s*serviceWorkerSettings:.*?\}\s*\}\);', '_flutter.loader.load();')
[IO.File]::WriteAllText($boot, $semSw, $utf8)

Write-Host "Página $versao gerada em docs/app. Falta o commit e o push."
$global:LASTEXITCODE = 0
