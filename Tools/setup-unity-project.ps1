# 一键完成 Day 0 的 Unity 工程搭建（需已登录并激活许可证）
# 用法: powershell -ExecutionPolicy Bypass -File F:\Projects\Mini1999\Tools\setup-unity-project.ps1
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$Unity   = "F:\Unity\Hub\Editor\2022.3.62f2\Editor\Unity.exe"
$Repo    = "F:\Projects\Mini1999"
$Temp    = "F:\Projects\Mini1999Unity"
$Log     = "F:\Downloads\unity-create.log"

if (-not (Test-Path $Unity)) { Write-Host "找不到 Unity: $Unity" -ForegroundColor Red; exit 1 }

# ---------- 1. 检查许可证 ----------
Write-Host "[1/5] 检查许可证…"
$probe = "F:\Downloads\unity-license-probe.log"
& $Unity -batchmode -quit -nographics -logFile $probe 2>$null | Out-Null
$probeText = if (Test-Path $probe) { Get-Content $probe -Raw } else { "" }
if ($probeText -match "No valid Unity Editor license found") {
    Write-Host "❌ 许可证未激活。" -ForegroundColor Red
    Write-Host "   打开 Unity Hub → 右上角登录 → Preferences → Licenses → Add → Get a free personal license"
    exit 2
}
Write-Host "✅ 许可证 OK" -ForegroundColor Green

# ---------- 2. 建临时工程 ----------
Write-Host "[2/5] 创建工程 $Temp …"
if (Test-Path $Temp) { Remove-Item -Recurse -Force $Temp }
if (Test-Path $Log) { Remove-Item $Log -Force }
& $Unity -createProject $Temp -quit -batchmode -nographics -logFile $Log

# 注意：Windows 上 Unity.exe 可能"先返回、后完成"（会重启自身进程），
# 所以不能立刻判断 Assets 是否存在，要等日志出现结束标记。
$deadline = (Get-Date).AddMinutes(15)
while ((Get-Date) -lt $deadline) {
    $logText = if (Test-Path $Log) { Get-Content $Log -Raw -ErrorAction SilentlyContinue } else { "" }
    if ($logText -match "Exiting batchmode successfully") { break }
    Start-Sleep -Seconds 5
}
if (-not (Test-Path (Join-Path $Temp "Assets"))) {
    Write-Host "❌ 工程创建失败，看日志: $Log" -ForegroundColor Red
    Get-Content $Log -Tail 20
    exit 3
}
Write-Host "✅ 工程已创建" -ForegroundColor Green

# ---------- 3. 合并进仓库目录 ----------
Write-Host "[3/5] 合并 Assets / Packages / ProjectSettings …"
& powershell -ExecutionPolicy Bypass -File (Join-Path $Repo "Tools\merge-unity-project.ps1") -From $Temp -To $Repo

# ---------- 4. 改成 2D 工程 ----------
Write-Host "[4/5] 配置 2D 与 TMP …"

$manifestPath = Join-Path $Repo "Packages\manifest.json"
$manifest = Get-Content $manifestPath -Raw -Encoding utf8 | ConvertFrom-Json
$deps = @{}
foreach ($p in $manifest.dependencies.PSObject.Properties) { $deps[$p.Name] = $p.Value }

if (-not $deps.ContainsKey("com.unity.feature.2d"))      { $deps["com.unity.feature.2d"] = "2.0.0" }
if (-not $deps.ContainsKey("com.unity.textmeshpro"))     { $deps["com.unity.textmeshpro"] = "3.0.6" }
if (-not $deps.ContainsKey("com.unity.ide.vscode"))      { $deps["com.unity.ide.vscode"] = "1.2.5" }

$ordered = [ordered]@{}
foreach ($k in ($deps.Keys | Sort-Object)) { $ordered[$k] = $deps[$k] }
$newManifest = [ordered]@{ dependencies = $ordered } | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText($manifestPath, $newManifest, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "   manifest.json 已加入 com.unity.feature.2d / textmeshpro / vscode"

# Default Behavior Mode: 0 = 3D, 1 = 2D
$esPath = Join-Path $Repo "ProjectSettings\EditorSettings.asset"
if (Test-Path $esPath) {
    $es = Get-Content $esPath -Raw -Encoding utf8
    if ($es -match "m_DefaultBehaviorMode:\s*\d") {
        $es = [regex]::Replace($es, "m_DefaultBehaviorMode:\s*\d", "m_DefaultBehaviorMode: 1")
        [System.IO.File]::WriteAllText($esPath, $es, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "   EditorSettings → Default Behavior Mode = 2D"
    }
}

# ---------- 5. 提交 ----------
Write-Host "[5/5] git commit …"
Push-Location $Repo
git add -A
git commit -m "day0: 创建 Unity 2022.3 2D 工程（Assets/Packages/ProjectSettings）" | Out-String | Write-Host
$hash = git log -1 --format="%h %s"
Pop-Location
Write-Host ""
Write-Host "✅ 完成: $hash" -ForegroundColor Green
Write-Host "下一步：Unity Hub → Add project from disk → $Repo → 打开后按 Play" -ForegroundColor Cyan
Write-Host "首次打开会自动下载 2D 包（几分钟），并提示 Import TMP Essentials。" -ForegroundColor Cyan
