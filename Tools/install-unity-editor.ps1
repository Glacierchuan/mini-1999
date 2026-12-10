# 静默安装 Unity 2022.3.62f2 到 F 盘（需要管理员权限）
# 用法: powershell -ExecutionPolicy Bypass -File install-unity-editor.ps1
$ErrorActionPreference = "Stop"

$Setup   = "F:\Downloads\Unity\UnitySetup64-2022.3.62f2.exe"
$Install = "F:\Unity\Hub\Editor\2022.3.62f2"

if (-not (Test-Path $Setup)) {
    Write-Host "找不到安装包: $Setup" -ForegroundColor Red
    Write-Host "请先运行: Start-BitsTransfer 或手动下载 https://download.unity3d.com/download_unity/7670c08855a9/Windows64EditorInstaller/UnitySetup64-2022.3.62f2.exe"
    exit 1
}

$sizeGB = [math]::Round((Get-Item $Setup).Length / 1GB, 2)
if ($sizeGB -lt 3.0) {
    Write-Host "安装包只有 $sizeGB GB，可能未下载完，先检查 BITS 任务状态。" -ForegroundColor Red
    exit 1
}

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "需要管理员权限，正在重新以管理员身份启动…" -ForegroundColor Yellow
    Start-Process powershell -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -NoExit -File `"$PSCommandPath`""
    exit
}

New-Item -ItemType Directory -Force -Path $Install | Out-Null
Write-Host "开始静默安装 Unity $sizeGB GB -> $Install" -ForegroundColor Cyan
# /S 静默 /D 安装目录（必须是最后一个参数，且路径不加引号）
$p = Start-Process -FilePath $Setup -ArgumentList "/S", "/D=$Install" -Wait -PassThru
Write-Host "安装进程退出码: $($p.ExitCode)"

$exe = Join-Path $Install "Editor\Unity.exe"
if (Test-Path $exe) {
    Write-Host "✅ 安装成功: $exe" -ForegroundColor Green
    & $exe -version
} else {
    Write-Host "⚠️ 未在预期路径找到 Unity.exe，请去 $Install 下确认（有的安装器会多套一层目录）" -ForegroundColor Yellow
    Get-ChildItem -Path $Install -Recurse -Filter Unity.exe -Depth 3 -ErrorAction SilentlyContinue | Select-Object FullName
}
