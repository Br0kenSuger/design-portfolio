[CmdletBinding()]
param(
    [switch]$Yes,
    [switch]$No,
    [switch]$Stats,
    [string]$Message = "",
    [string]$Learn = ""
)

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $repo

if (-not (Test-Path (Join-Path $repo ".git"))) {
    Write-Host "错误：$repo 不是 Git 仓库。" -ForegroundColor Red
    exit 1
}

function Get-AllCommits {
    git log --date=short --pretty=format:"%ad|%s" 2>$null
}

if ($Stats) {
    $lines = @(Get-AllCommits)
    if ($lines.Count -eq 0) {
        Write-Host "还没有提交记录。" -ForegroundColor Yellow
        exit 0
    }

    $rows = foreach ($l in $lines) {
        $p = $l -split '\|', 2
        [pscustomobject]@{ Date = $p[0]; Subject = $p[1] }
    }

    $byDay = $rows | Group-Object Date | ForEach-Object {
        $noCount = @($_.Group | Where-Object { $_.Subject -match '无产出' }).Count
        [pscustomobject]@{
            Date  = $_.Name
            Type  = if ($noCount -eq $_.Count) { "无产出" } else { "有产出" }
            Count = $_.Count
        }
    } | Sort-Object Date

    $prod = @($byDay | Where-Object { $_.Type -eq "有产出" }).Count
    $emptyDays = @($byDay | Where-Object { $_.Type -eq "无产出" }).Count

    Write-Host ""
    Write-Host "最近 7 天：" -ForegroundColor Cyan
    $byDay | Select-Object -Last 7 | ForEach-Object {
        $color = if ($_.Type -eq "有产出") { "Green" } else { "DarkGray" }
        Write-Host ("  {0}  {1}" -f $_.Date, $_.Type) -ForegroundColor $color
    }

    $set = @{}
    $byDay | ForEach-Object { $set[$_.Date] = $true }
    $cursor = Get-Date
    if (-not $set[$cursor.ToString("yyyy-MM-dd")]) { $cursor = $cursor.AddDays(-1) }
    $streak = 0
    while ($set[$cursor.ToString("yyyy-MM-dd")]) {
        $streak++
        $cursor = $cursor.AddDays(-1)
    }

    Write-Host ""
    Write-Host ("总计：有产出 {0} 天 / 无产出 {1} 天 / 连续 {2} 天" -f $prod, $emptyDays, $streak) -ForegroundColor Cyan
    exit 0
}

$today = Get-Date -Format "yyyy-MM-dd"

$productive = $null
if ($Yes -and $No) {
    Write-Host "不能同时指定 -Yes 和 -No。" -ForegroundColor Red
    exit 1
} elseif ($Yes) {
    $productive = $true
} elseif ($No) {
    $productive = $false
} else {
    $ans = Read-Host "今天有产出吗？(y = 有, n = 无)"
    $productive = $ans -match '^(y|Y|是|有)'
}

if ($productive) {
    if ([string]::IsNullOrWhiteSpace($Message)) {
        $Message = Read-Host "今天做了什么？(一句话，直接回车用默认)"
    }
    if ([string]::IsNullOrWhiteSpace($Message)) { $Message = "有产出" }
} else {
    if (-not $PSBoundParameters.ContainsKey('Learn')) {
        $Learn = Read-Host "今天学了什么？(可留空)"
    }
    if ([string]::IsNullOrWhiteSpace($Learn)) {
        $Message = "无产出（保持连续性）"
    } else {
        $Message = "无产出：$Learn"
    }
}

$logDir = Join-Path $repo "log"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$logFile = Join-Path $logDir "$today.md"
$statusText = if ($productive) { "有产出" } else { "无产出" }
$doneLine = if ($productive) { $Message } else { "无（休息/复习/其他）" }
$learnLine = if ($productive) { "" } else { $Learn }

if (-not (Test-Path $logFile)) {
    $log = @"
# $today

状态：$statusText

## 完成
- $doneLine

## 学习
- $learnLine

## 卡点
- 

## 明天第一件事
- 
"@
    Set-Content -Path $logFile -Value $log -Encoding UTF8
} else {
    Write-Host "日志已存在，跳过：$logFile" -ForegroundColor DarkGray
}

git add -A
$changes = @(git status --porcelain)

if ($changes.Count -gt 0) {
    git commit -m "$today $Message" | Out-Host
} else {
    git commit --allow-empty -m "$today $Message" | Out-Host
}

Write-Host ""
Write-Host "推送到 GitHub..." -ForegroundColor Cyan
$pushOutput = cmd /c "git push 2>&1"
$pushCode = $LASTEXITCODE
if ($pushCode -ne 0) {
    Write-Host "push 失败：本地已提交，明天再推也不丢。" -ForegroundColor Yellow
    @($pushOutput -split "`r?`n" | Where-Object { $_ -ne "" }) | Select-Object -First 2 | ForEach-Object { Write-Host ("  " + $_) -ForegroundColor DarkGray }
} else {
    Write-Host "push 成功。" -ForegroundColor Green
}

Write-Host ""
Write-Host "完成。日志：$logFile" -ForegroundColor Green