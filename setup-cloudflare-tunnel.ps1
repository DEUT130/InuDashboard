# Cloudflare Tunnel 설정 스크립트
# 이 스크립트는 PowerShell 관리자 모드에서 실행해야 합니다.

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Superset Cloudflare Tunnel 설정 도구" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Cloudflared 설치 확인
Write-Host "[1/6] Cloudflared 설치 확인..." -ForegroundColor Yellow

if (Get-Command cloudflared -ErrorAction SilentlyContinue) {
    Write-Host "✓ Cloudflared가 이미 설치되어 있습니다." -ForegroundColor Green
    cloudflared --version
} else {
    Write-Host "✗ Cloudflared가 설치되지 않았습니다." -ForegroundColor Red
    Write-Host ""
    Write-Host "설치 방법 1: 직접 다운로드" -ForegroundColor Cyan
    Write-Host "  Invoke-WebRequest -Uri 'https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe' -OutFile '$env:USERPROFILE\Downloads\cloudflared.exe'"
    Write-Host "  Move-Item '$env:USERPROFILE\Downloads\cloudflared.exe' 'C:\Windows\System32\cloudflared.exe'"
    Write-Host ""
    Write-Host "설치 방법 2: Chocolatey 사용" -ForegroundColor Cyan
    Write-Host "  choco install cloudflared"
    Write-Host ""
    exit 1
}

Write-Host ""

# 2. Cloudflare 로그인
Write-Host "[2/6] Cloudflare 로그인" -ForegroundColor Yellow
Write-Host "브라우저가 열리면 Cloudflare 계정으로 로그인하세요."
Write-Host "계속하려면 Enter를 누르세요..." -ForegroundColor Cyan
Read-Host

cloudflared tunnel login

if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ 로그인에 실패했습니다." -ForegroundColor Red
    exit 1
}

Write-Host "✓ 로그인 성공!" -ForegroundColor Green
Write-Host ""

# 3. Tunnel 이름 입력
Write-Host "[3/6] Tunnel 생성" -ForegroundColor Yellow
$tunnelName = Read-Host "Tunnel 이름을 입력하세요 (예: superset-tunnel)"

if ([string]::IsNullOrWhiteSpace($tunnelName)) {
    $tunnelName = "superset-tunnel"
    Write-Host "기본 이름 사용: $tunnelName" -ForegroundColor Cyan
}

cloudflared tunnel create $tunnelName

if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Tunnel 생성에 실패했습니다." -ForegroundColor Red
    exit 1
}

Write-Host "✓ Tunnel 생성 성공!" -ForegroundColor Green
Write-Host ""

# 4. Tunnel ID 가져오기
$tunnelInfo = cloudflared tunnel list | Select-String -Pattern $tunnelName
if ($tunnelInfo) {
    $tunnelId = ($tunnelInfo -split '\s+')[0]
    Write-Host "✓ Tunnel ID: $tunnelId" -ForegroundColor Green
} else {
    Write-Host "✗ Tunnel ID를 가져올 수 없습니다." -ForegroundColor Red
    exit 1
}

Write-Host ""

# 5. 도메인 선택
Write-Host "[4/6] 도메인 설정" -ForegroundColor Yellow
Write-Host "1. 본인 도메인 사용 (예: superset.yourdomain.com)"
Write-Host "2. 무료 Cloudflare 도메인 사용 (예: superset-$tunnelId.trycloudflare.com)"
Write-Host "3. 임시 도메인 사용 (Tunnel 종료 시 사라짐)"

$domainChoice = Read-Host "선택 (1/2/3)"

switch ($domainChoice) {
    "1" {
        $hostname = Read-Host "사용할 도메인을 입력하세요 (예: superset.yourdomain.com)"
        
        # DNS 라우팅 설정
        Write-Host "DNS 라우팅 설정 중..." -ForegroundColor Cyan
        cloudflared tunnel route dns $tunnelId $hostname
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ DNS 설정 완료!" -ForegroundColor Green
        } else {
            Write-Host "✗ DNS 설정에 실패했습니다." -ForegroundColor Red
            Write-Host "Cloudflare Dashboard에서 수동으로 CNAME 레코드를 추가하세요." -ForegroundColor Yellow
        }
    }
    "2" {
        $hostname = "superset-$tunnelId.trycloudflare.com"
        Write-Host "사용할 도메인: https://$hostname" -ForegroundColor Green
    }
    "3" {
        Write-Host "임시 도메인을 사용합니다. 다음 명령어로 Tunnel을 시작하세요:" -ForegroundColor Cyan
        Write-Host "  cloudflared tunnel --url http://localhost:8088" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Tunnel이 시작되면 자동으로 생성된 URL이 표시됩니다." -ForegroundColor Cyan
        exit 0
    }
    default {
        Write-Host "✗ 잘못된 선택입니다." -ForegroundColor Red
        exit 1
    }
}

Write-Host ""

# 6. config.yml 생성
Write-Host "[5/6] 설정 파일 생성" -ForegroundColor Yellow

$configDir = "$env:USERPROFILE\.cloudflared"
$configPath = "$configDir\config.yml"
$credentialsPath = "$configDir\$tunnelId.json"

$configContent = @"
tunnel: $tunnelId
credentials-file: $credentialsPath

ingress:
  - hostname: $hostname
    service: http://localhost:8088
  
  - service: http_status:404
"@

# config.yml 저장
Set-Content -Path $configPath -Value $configContent

Write-Host "✓ 설정 파일 생성 완료: $configPath" -ForegroundColor Green
Write-Host ""

# 7. Superset 설정 업데이트 안내
Write-Host "[6/6] Superset 설정 업데이트 필요" -ForegroundColor Yellow
Write-Host ""
Write-Host "superset_config.py 파일을 열고 다음을 수정하세요:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. CORS_OPTIONS의 origins에 추가:" -ForegroundColor White
Write-Host "   `"https://$hostname`"" -ForegroundColor Yellow
Write-Host ""
Write-Host "2. TALISMAN_CONFIG의 frame-ancestors에 추가:" -ForegroundColor White
Write-Host "   `"https://$hostname`"" -ForegroundColor Yellow
Write-Host ""
Write-Host "3. HTTPS 설정 변경:" -ForegroundColor White
Write-Host "   force_https: True" -ForegroundColor Yellow
Write-Host "   SESSION_COOKIE_SECURE: True" -ForegroundColor Yellow
Write-Host ""
Write-Host "4. Docker 재시작:" -ForegroundColor White
Write-Host "   docker-compose restart superset" -ForegroundColor Yellow
Write-Host ""

# 8. Tunnel 실행 안내
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "설정 완료!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "다음 명령어로 Tunnel을 시작하세요:" -ForegroundColor Cyan
Write-Host ""
Write-Host "방법 1: 직접 실행 (테스트용)" -ForegroundColor Yellow
Write-Host "  cloudflared tunnel run $tunnelName" -ForegroundColor White
Write-Host ""
Write-Host "방법 2: Windows 서비스로 등록 (자동 시작)" -ForegroundColor Yellow
Write-Host "  cloudflared service install" -ForegroundColor White
Write-Host "  Start-Service cloudflared" -ForegroundColor White
Write-Host ""
Write-Host "Tunnel이 시작되면 다음 URL로 접속할 수 있습니다:" -ForegroundColor Cyan
Write-Host "  https://$hostname" -ForegroundColor Green
Write-Host ""



