# Public 역할 권한 자동 설정 스크립트 (PowerShell)
# 관리자 모드로 실행 필요

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Public 역할 권한 자동 설정" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 권한 목록
$permissions = @(
    @{permission="can read"; view="Dashboard"},
    @{permission="can read"; view="Chart"},
    @{permission="can read"; view="Dataset"},
    @{permission="can dashboard"; view="Superset"},
    @{permission="can slice"; view="Superset"},
    @{permission="can explore"; view="Superset"},
    @{permission="can explore json"; view="Superset"},
    @{permission="can get embedded"; view="Dashboard"},
    @{permission="can read"; view="DashboardPermalinkRestApi"},
    @{permission="all datasource access"; view="all_datasource_access"}
)

Write-Host "추가할 권한:" -ForegroundColor Yellow
foreach ($perm in $permissions) {
    Write-Host "  - $($perm.permission) on $($perm.view)" -ForegroundColor White
}
Write-Host ""

# 확인
$confirm = Read-Host "권한을 추가하시겠습니까? (y/n)"
if ($confirm -ne "y") {
    Write-Host "취소되었습니다." -ForegroundColor Red
    exit
}

Write-Host ""
Write-Host "권한 추가 중..." -ForegroundColor Cyan

$successCount = 0
$errorCount = 0

foreach ($perm in $permissions) {
    Write-Host "추가 중: $($perm.permission) on $($perm.view)..." -NoNewline
    
    $cmd = "superset fab add-permission-role --role Public --permission `"$($perm.permission)`" --view-menu `"$($perm.view)`""
    
    try {
        docker-compose exec -T superset bash -c $cmd 2>&1 | Out-Null
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host " ✓" -ForegroundColor Green
            $successCount++
        } else {
            Write-Host " ⚠ (이미 존재하거나 오류)" -ForegroundColor Yellow
            $errorCount++
        }
    }
    catch {
        Write-Host " ✗" -ForegroundColor Red
        $errorCount++
    }
    
    Start-Sleep -Milliseconds 500
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "완료!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "성공: $successCount" -ForegroundColor Green
Write-Host "건너뜀/오류: $errorCount" -ForegroundColor Yellow
Write-Host ""
Write-Host "다음 단계:" -ForegroundColor Cyan
Write-Host "1. 시크릿 모드로 브라우저 열기" -ForegroundColor White
Write-Host "2. 대시보드 URL 접속:" -ForegroundColor White
Write-Host "   https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/1/?standalone=true" -ForegroundColor Yellow
Write-Host "3. 로그인 없이 대시보드가 보이는지 확인" -ForegroundColor White
Write-Host ""



