# C盘清理脚本
# 安全清理常见的临时文件和缓存

Write-Host "=== C盘清理工具 ===" -ForegroundColor Cyan
Write-Host ""

$freedSpace = 0

# 1. 清理临时文件
Write-Host "1. 清理临时文件..." -ForegroundColor Yellow
$tempPath = $env:TEMP
if (Test-Path $tempPath) {
    $tempSize = (Get-ChildItem $tempPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    Write-Host "   临时文件夹大小: $([math]::Round($tempSize/1MB,2)) MB"
    
    try {
        Remove-Item "$tempPath\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "   ✓ 已清理临时文件" -ForegroundColor Green
        $freedSpace += $tempSize
    } catch {
        Write-Host "   ✗ 清理失败: $_" -ForegroundColor Red
    }
}

# 2. 清理Windows更新缓存
Write-Host "`n2. 清理Windows更新缓存..." -ForegroundColor Yellow
$windowsUpdatePath = "C:\Windows\SoftwareDistribution\Download"
if (Test-Path $windowsUpdatePath) {
    try {
        $updateSize = (Get-ChildItem $windowsUpdatePath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        Write-Host "   Windows更新缓存大小: $([math]::Round($updateSize/1MB,2)) MB"
        
        Stop-Service -Name wuauserv -Force -ErrorAction SilentlyContinue
        Remove-Item "$windowsUpdatePath\*" -Recurse -Force -ErrorAction SilentlyContinue
        Start-Service -Name wuauserv -ErrorAction SilentlyContinue
        Write-Host "   ✓ 已清理Windows更新缓存" -ForegroundColor Green
        $freedSpace += $updateSize
    } catch {
        Write-Host "   ✗ 清理失败: $_" -ForegroundColor Red
    }
}

# 3. 清理回收站
Write-Host "`n3. 清理回收站..." -ForegroundColor Yellow
$recycleBin = "C:\`$Recycle.Bin"
if (Test-Path $recycleBin) {
    try {
        $recycleSize = (Get-ChildItem $recycleBin -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        Write-Host "   回收站大小: $([math]::Round($recycleSize/1MB,2)) MB"
        
        Clear-RecycleBin -Force -ErrorAction SilentlyContinue
        Write-Host "   ✓ 已清空回收站" -ForegroundColor Green
        $freedSpace += $recycleSize
    } catch {
        Write-Host "   ✗ 清理失败: $_" -ForegroundColor Red
    }
}

# 4. 清理浏览器缓存（Chrome）
Write-Host "`n4. 清理Chrome浏览器缓存..." -ForegroundColor Yellow
$chromeCache = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"
if (Test-Path $chromeCache) {
    try {
        $chromeSize = (Get-ChildItem $chromeCache -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        Write-Host "   Chrome缓存大小: $([math]::Round($chromeSize/1MB,2)) MB"
        
        Remove-Item "$chromeCache\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "   ✓ 已清理Chrome缓存" -ForegroundColor Green
        $freedSpace += $chromeSize
    } catch {
        Write-Host "   ✗ 清理失败: $_" -ForegroundColor Red
    }
}

# 5. 清理浏览器缓存（Edge）
Write-Host "`n5. 清理Edge浏览器缓存..." -ForegroundColor Yellow
$edgeCache = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
if (Test-Path $edgeCache) {
    try {
        $edgeSize = (Get-ChildItem $edgeCache -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        Write-Host "   Edge缓存大小: $([math]::Round($edgeSize/1MB,2)) MB"
        
        Remove-Item "$edgeCache\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "   ✓ 已清理Edge缓存" -ForegroundColor Green
        $freedSpace += $edgeSize
    } catch {
        Write-Host "   ✗ 清理失败: $_" -ForegroundColor Red
    }
}

# 6. 清理Windows日志文件
Write-Host "`n6. 清理Windows日志文件..." -ForegroundColor Yellow
$logsPath = "C:\Windows\Logs"
if (Test-Path $logsPath) {
    try {
        $logsSize = (Get-ChildItem $logsPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        Write-Host "   Windows日志大小: $([math]::Round($logsSize/1MB,2)) MB"
        
        Get-ChildItem $logsPath -Recurse -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
        Write-Host "   ✓ 已清理Windows日志" -ForegroundColor Green
        $freedSpace += $logsSize
    } catch {
        Write-Host "   ✗ 清理失败: $_" -ForegroundColor Red
    }
}

# 7. 清理Prefetch文件
Write-Host "`n7. 清理Prefetch文件..." -ForegroundColor Yellow
$prefetchPath = "C:\Windows\Prefetch"
if (Test-Path $prefetchPath) {
    try {
        $prefetchSize = (Get-ChildItem $prefetchPath -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        Write-Host "   Prefetch大小: $([math]::Round($prefetchSize/1MB,2)) MB"
        
        Get-ChildItem $prefetchPath -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
        Write-Host "   ✓ 已清理Prefetch文件" -ForegroundColor Green
        $freedSpace += $prefetchSize
    } catch {
        Write-Host "   ✗ 清理失败: $_" -ForegroundColor Red
    }
}

# 显示清理结果
Write-Host "`n=== 清理完成 ===" -ForegroundColor Cyan
Write-Host "总共释放空间: $([math]::Round($freedSpace/1MB,2)) MB ($([math]::Round($freedSpace/1GB,2)) GB)" -ForegroundColor Green
Write-Host ""

# 显示当前C盘状态
$drive = Get-PSDrive C
Write-Host "当前C盘状态:" -ForegroundColor Yellow
Write-Host "  已使用: $([math]::Round($drive.Used/1GB,2)) GB"
Write-Host "  可用空间: $([math]::Round($drive.Free/1GB,2)) GB"
Write-Host ""

Write-Host "提示: 如需释放更多空间，请考虑:" -ForegroundColor Cyan
Write-Host "  1. 卸载不常用的应用程序"
Write-Host "  2. 清理大文件（如视频、安装包等）"
Write-Host "  3. 将大文件移动到其他磁盘"
Write-Host "  4. 使用磁盘清理工具（磁盘清理）"
Write-Host ""
