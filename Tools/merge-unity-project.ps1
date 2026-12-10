# 把 Unity Hub 新建的工程（如 F:\Projects\Mini1999Unity）合并进当前仓库目录
# 用法: powershell -ExecutionPolicy Bypass -File F:\Projects\Mini1999\Tools\merge-unity-project.ps1 [-From F:\Projects\Mini1999Unity]
param(
    [string]$From = "F:\Projects\Mini1999Unity",
    [string]$To   = "F:\Projects\Mini1999"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $From)) {
    Write-Host "找不到源工程: $From" -ForegroundColor Red
    Write-Host "请先确认 Unity Hub 新建工程的实际路径，然后用 -From 指定。"
    exit 1
}
if (-not (Test-Path (Join-Path $From "Assets"))) {
    Write-Host "$From 下没有 Assets 目录，看起来不是 Unity 工程。" -ForegroundColor Red
    exit 1
}

# 备份现有 Docs 等文件不受影响，只合并 Unity 三件套
$items = @("Assets", "Packages", "ProjectSettings")
foreach ($i in $items) {
    $src = Join-Path $From $i
    if (-not (Test-Path $src)) { continue }
    $dst = Join-Path $To $i
    if (Test-Path $dst) {
        Write-Host "目标已存在 $dst，跳过（避免覆盖）。如需覆盖请先手动备份。" -ForegroundColor Yellow
        continue
    }
    Write-Host "移动 $src -> $dst"
    Move-Item -LiteralPath $src -Destination $dst
}

# 清理临时工程目录（只剩空壳才删）
$left = Get-ChildItem -LiteralPath $From -Force -ErrorAction SilentlyContinue
if (-not $left) {
    Remove-Item -LiteralPath $From -Recurse -Force
    Write-Host "已删除空目录 $From"
} else {
    Write-Host "$From 还有内容，未删除：" -ForegroundColor Yellow
    $left | Select-Object -ExpandProperty Name
}

Write-Host ""
Write-Host "合并完成。现在可以在 Unity Hub 里 Add project from disk -> $To" -ForegroundColor Green
Write-Host "然后执行: cd $To; git add -A; git commit -m 'day0: create unity 2d project'" -ForegroundColor Green
