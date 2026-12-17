# 直接调用 XeLaTeX，自包含保留三册原目录路由，不需要 Python。
param(
    [Alias('Volume')][ValidateSet('calculus','linear','probability','all')][string] $Book = 'all'
)
$ErrorActionPreference = 'Stop'
$Config = @{
    calculus = @{
        Dir = 'calculus/layout'; Pdf = '高等数学18讲.pdf'; Main = '../main.tex'; Inputs = '.;..;../../shared/latex;../../shared/latex/proofs;../../shared/latex/fonts;'
    }
    linear = @{
        Dir = 'linear'; Main = 'main.tex'; Inputs = 'series-final-overrides;numbered-clouds-overrides;.;../shared/latex;../shared/latex/proofs;../shared/latex/fonts;'
    }
    probability = @{
        Dir = 'probability'; Main = 'main.tex'; Inputs = 'series-final-overrides;shared-cover-overrides;numbered-clouds-overrides;.;assets-original;../shared/latex;../shared/latex/proofs;../shared/latex/fonts;'
    }
}
$Volumes = if ($Book -eq 'all') { @('calculus','linear','probability') } else { @($Book.ToLowerInvariant()) }
$TeXBefore = $env:TEXINPUTS
try {
    foreach ($V in $Volumes) {
        $C = $Config[$V]
        $Out = Join-Path $PSScriptRoot ('编译输出/{0}/{1}-{2}' -f $V,(Get-Date -Format 'yyyyMMdd-HHmmss'),$PID)
        $null = New-Item -ItemType Directory -Path $Out -ErrorAction Stop
        $env:TEXINPUTS = $C.Inputs
        Push-Location -LiteralPath (Join-Path $PSScriptRoot $C.Dir)
        try {
            foreach ($I in 1..3) {
                & xelatex -no-shell-escape -halt-on-error -interaction=nonstopmode -file-line-error -recorder -jobname=main "-output-directory=$Out" $C.Main
                if ($LASTEXITCODE -ne 0) { throw "$V XeLaTeX pass $I failed; see $Out" }
            }
        } finally { Pop-Location }
        $Result = Join-Path $Out 'main.pdf'
        if ($C.Pdf) {
            $Named = Join-Path $Out $C.Pdf
            if (Test-Path -LiteralPath $Named) { throw "An output with this name already exists: $Named" }
            Move-Item -LiteralPath $Result -Destination $Named
            $Result = $Named
        }
        Write-Output $Result
    }
} finally { $env:TEXINPUTS = $TeXBefore }
