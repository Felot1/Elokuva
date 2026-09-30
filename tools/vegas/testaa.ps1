param([string]$VegasDll = 'C:\Program Files\VEGAS\VEGAS Pro 23.0\ScriptPortal.Vegas.dll')
$ErrorActionPreference = 'Stop'
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $VegasDll)) { throw 'Anna -VegasDll-polku asennetun VEGASin rajapintakirjastoon.' }
$testRoot = Join-Path ([IO.Path]::GetTempPath()) ('elokuva-vegas-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $testRoot | Out-Null
try {
    foreach ($kind in @('aanimerkit','repliikit')) {
        $exe = Join-Path $testRoot ($kind + '.exe')
        $source = Join-Path $PSScriptRoot ('Tuo_' + $kind + '.cs')
        $test = Join-Path $PSScriptRoot 'Testaa_tuonti.cs'
        $compileArgs = @('/nologo','/codepage:65001','/target:exe','/main:Tuontitestit',"/out:$exe", "/reference:$VegasDll",'/reference:System.Windows.Forms.dll','/reference:System.Drawing.dll')
        if ($kind -eq 'repliikit') { $compileArgs += '/define:REPLIIKIT' }
        & $compiler @compileArgs $source $test
        if ($LASTEXITCODE -ne 0) { throw "Käännös epäonnistui: $kind" }
        & $exe $VegasDll
        if ($LASTEXITCODE -ne 0) { throw "Testi epäonnistui: $kind" }
    }
} finally {
    # Poistetaan vain tämän ajon kaksi nimettyä tiedostoa ja tyhjä hakemisto.
    foreach ($name in @('aanimerkit.exe','repliikit.exe')) {
        $file = Join-Path $testRoot $name
        if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file }
    }
    Remove-Item -LiteralPath $testRoot
}
