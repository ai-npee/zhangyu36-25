# 张宇 2025 三册。直接调用 XeLaTeX；普通版与仅题干的做题本独立。
param(
    [Alias('Volume')][ValidateSet('calculus','linear','probability','all')][string] $Book = 'all',
    [ValidateSet('book','workbook')][string] $Mode = 'book'
)
$ErrorActionPreference = 'Stop'
$Books = @{
    calculus = @{
        Dir = 'calculus/layout'; Tex = '../main.tex'; Pdf = '张宇强化36讲 高等数学分册.pdf'; Inputs = '.;..;../../shared/latex;../../shared/latex/proofs;../../shared/latex/fonts;'
    }
    linear = @{
        Dir = 'linear'; Tex = 'main.tex'; Pdf = '张宇强化36讲 线性代数分册.pdf'; Inputs = 'series-final-overrides;numbered-clouds-overrides;.;../shared/latex;../shared/latex/proofs;../shared/latex/fonts;'
    }
    probability = @{
        Dir = 'probability'; Tex = 'main.tex'; Pdf = '张宇强化36讲 概率论与数理统计分册.pdf'; Inputs = 'series-final-overrides;shared-cover-overrides;numbered-clouds-overrides;.;assets-original;../shared/latex;../shared/latex/proofs;../shared/latex/fonts;'
    }
}
$Workbooks = @{
    calculus = @{
        Dir = 'calculus/layout'; Tex = '../workbook.tex'; Pdf = '[做题本] 张宇强化36讲 高等数学分册.pdf'
        Inputs = '../workbook;.;..;../../shared/latex;../../shared/latex/proofs;../../shared/latex/fonts;'
    }
    linear = @{
        Dir = 'linear'; Tex = 'workbook.tex'; Pdf = '[做题本] 张宇强化36讲 线性代数分册.pdf'
        Inputs = 'series-final-overrides;numbered-clouds-overrides;.;../shared/latex;../shared/latex/proofs;../shared/latex/fonts;'
    }
    probability = @{
        Dir = 'probability'; Tex = 'workbook.tex'; Pdf = '[做题本] 张宇强化36讲 概率论与数理统计分册.pdf'
        Inputs = 'series-final-overrides;shared-cover-overrides;numbered-clouds-overrides;.;assets-original;../shared/latex;../shared/latex/proofs;../shared/latex/fonts;'
    }
}
$Volumes = if ($Book -eq 'all') { @('calculus','linear','probability') } else { @($Book.ToLowerInvariant()) }
$WorkbookMode = $Mode -eq 'workbook'
$Config = if ($WorkbookMode) { $Workbooks } else { $Books }
$Root = (Resolve-Path -LiteralPath $PSScriptRoot).ProviderPath
$Prefix = $Root + [IO.Path]::DirectorySeparatorChar
if ($WorkbookMode -and -not (Test-Path -LiteralPath (Join-Path $Root 'shared/latex/zy36-workbook.sty') -PathType Leaf)) { throw '缺少共享做题本样式，未开始编译。' }
# Verify every requested entry before creating any output, particularly all/workbook.
foreach ($V in $Volumes) {
    $C = $Config[$V]
    $Dir = Join-Path $Root $C.Dir
    $Entry = [IO.Path]::GetFullPath((Join-Path $Dir $C.Tex))
    if (-not $Entry.StartsWith($Prefix,[StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $Dir -PathType Container) -or -not (Test-Path -LiteralPath $Entry -PathType Leaf)) {
        throw "未找到 $V 的 $Mode 入口：$Entry。未开始编译。"
    }
}
$null = Get-Command xelatex -ErrorAction Stop
$Tag = ('{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'),$PID)
$Base = [IO.Path]::GetFullPath((Join-Path $Root '编译输出'))
$ReadyRoot = [IO.Path]::GetFullPath((Join-Path $Base 'workbook'))
if ($WorkbookMode) {
    $Stage = [IO.Path]::GetFullPath((Join-Path $Base ('workbook-pending-' + $Tag)))
    $Ready = [IO.Path]::GetFullPath((Join-Path $ReadyRoot $Tag))
    if ((Split-Path -Parent $Base) -cne $Root -or (Split-Path -Parent $Stage) -cne $Base -or (Split-Path -Parent $Ready) -cne $ReadyRoot -or (Test-Path -LiteralPath $Stage) -or (Test-Path -LiteralPath $Ready)) { throw '做题本输出位置冲突。' }
    foreach ($P in @($Root,$Base,$ReadyRoot)) {
        if ((Test-Path -LiteralPath $P) -and ((Get-Item -LiteralPath $P).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "输出路径不能是重解析点：$P" }
    }
}
$TeXBefore = $env:TEXINPUTS
try {
    foreach ($V in $Volumes) {
        $C = $Config[$V]
        $Out = if ($WorkbookMode) { Join-Path $Stage $V } else { Join-Path $Base "$V/$Tag" }
        $null = New-Item -ItemType Directory -Path $Out -ErrorAction Stop
        $env:TEXINPUTS = $C.Inputs
        Push-Location -LiteralPath (Join-Path $Root $C.Dir)
        try {
            foreach ($I in 1..3) {
                & xelatex -no-shell-escape -halt-on-error -interaction=nonstopmode -file-line-error -recorder -jobname=main "-output-directory=$Out" $C.Tex
                if ($LASTEXITCODE -ne 0) { throw "$V $Mode 第 $I 遍编译失败。检查 $Out，未发布任何做题本。" }
            }
        } finally { Pop-Location }
        $Result = Join-Path $Out 'main.pdf'
        if (-not (Test-Path -LiteralPath $Result -PathType Leaf) -or (Get-Item -LiteralPath $Result).Length -lt 100) { throw "缺少 $V 的有效输出 PDF。" }
        if ($C.Pdf -ne 'main.pdf') {
            $Named = [IO.Path]::GetFullPath((Join-Path $Out $C.Pdf))
            if ((Split-Path -Parent $Named) -cne $Out -or (Test-Path -LiteralPath $Named)) { throw "输出名称冲突：$Named" }
            Move-Item -LiteralPath $Result -Destination $Named
            $Result = $Named
        }
        if (-not $WorkbookMode) { Write-Output $Result }
    }
    if ($WorkbookMode) {
        # All requested workbooks succeeded; publish them together by one same-volume rename.
        if ((Resolve-Path -LiteralPath $Stage).ProviderPath -cne $Stage -or (Test-Path -LiteralPath $Ready)) { throw '做题本暂存目录已改变。' }
        if (@(Get-ChildItem -LiteralPath $Stage -Recurse -Force | Where-Object {$_.Attributes -band [IO.FileAttributes]::ReparsePoint}).Count -gt 0) { throw '做题本输出中有重解析点，未交付。' }
        $null = [IO.Directory]::CreateDirectory($ReadyRoot)
        if ((Resolve-Path -LiteralPath $ReadyRoot).ProviderPath -cne $ReadyRoot -or (Split-Path -Parent $Ready) -cne $ReadyRoot -or ((Get-Item -LiteralPath $ReadyRoot).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw '交付目录已改变。' }
        Move-Item -LiteralPath $Stage -Destination $Ready
        foreach ($V in $Volumes) { Write-Output (Join-Path (Join-Path $Ready $V) $Workbooks[$V].Pdf) }
    }
} finally { $env:TEXINPUTS = $TeXBefore }
