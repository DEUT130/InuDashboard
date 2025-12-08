# Cloudflare Tunnel로 Superset 외부 공개하기

이 가이드는 로컬에서 실행 중인 Superset을 Cloudflare Tunnel을 통해 HTTPS로 외부에 공개하는 방법을 설명합니다.

## 📋 목차
1. [Cloudflare Tunnel 설정](#1-cloudflare-tunnel-설정)
2. [Superset 설정 업데이트](#2-superset-설정-업데이트)
3. [대시보드 생성 및 공유](#3-대시보드-생성-및-공유)
4. [문제 해결](#4-문제-해결)

---

## 1. Cloudflare Tunnel 설정

### 1-1. Cloudflare 계정 및 도메인

**필요한 것:**
- Cloudflare 무료 계정
- 도메인 (선택사항 - Cloudflare가 제공하는 무료 서브도메인 사용 가능)

**계정이 없다면:**
1. https://dash.cloudflare.com/sign-up 에서 가입
2. (선택사항) 본인 도메인을 Cloudflare로 이전하거나, Cloudflare가 제공하는 `*.trycloudflare.com` 무료 서브도메인 사용

---

### 1-2. Cloudflared 설치

#### Windows (PowerShell 관리자 모드)

```powershell
# 다운로드 링크로 직접 설치
Invoke-WebRequest -Uri "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe" -OutFile "$env:USERPROFILE\Downloads\cloudflared.exe"

# 시스템 PATH에 추가 (선택사항)
Move-Item "$env:USERPROFILE\Downloads\cloudflared.exe" "C:\Windows\System32\cloudflared.exe"
```

**또는 Chocolatey 사용:**
```powershell
choco install cloudflared
```

#### 설치 확인
```powershell
cloudflared --version
```

---

### 1-3. Cloudflare 로그인

```powershell
cloudflared tunnel login
```

이 명령어를 실행하면:
1. 브라우저가 자동으로 열림
2. Cloudflare 계정으로 로그인
3. 사용할 도메인 선택 (또는 새 도메인 생성)
4. 인증 완료

✅ 인증 파일이 `C:\Users\<사용자명>\.cloudflared\cert.pem`에 저장됩니다.

---

### 1-4. Tunnel 생성

```powershell
cloudflared tunnel create superset-tunnel
```

**출력 예시:**
```
Tunnel credentials written to C:\Users\dslab\.cloudflared\<TUNNEL_ID>.json
Created tunnel superset-tunnel with id <TUNNEL_ID>
```

📝 **TUNNEL_ID를 메모해두세요!** (예: `a1b2c3d4-e5f6-7890-abcd-ef1234567890`)

---

### 1-5. Tunnel 설정 파일 생성

`C:\Users\dslab\.cloudflared\config.yml` 파일을 생성합니다:

```yaml
tunnel: <YOUR_TUNNEL_ID>  # 위에서 받은 TUNNEL_ID
credentials-file: C:\Users\dslab\.cloudflared\<YOUR_TUNNEL_ID>.json

ingress:
  # Superset 웹 인터페이스
  - hostname: superset.yourdomain.com  # 원하는 도메인으로 변경
    service: http://localhost:8088
  
  # Catch-all rule (필수)
  - service: http_status:404
```

**도메인이 없다면 무료 Cloudflare 도메인 사용:**
```yaml
tunnel: <YOUR_TUNNEL_ID>
credentials-file: C:\Users\dslab\.cloudflared\<YOUR_TUNNEL_ID>.json

ingress:
  # 무료 Cloudflare 서브도메인 사용
  - hostname: superset-<YOUR_TUNNEL_ID>.trycloudflare.com
    service: http://localhost:8088
  
  - service: http_status:404
```

---

### 1-6. DNS 설정 (도메인이 있는 경우)

본인 도메인을 사용한다면 DNS 레코드를 추가해야 합니다:

```powershell
cloudflared tunnel route dns <TUNNEL_ID> superset.yourdomain.com
```

**예시:**
```powershell
cloudflared tunnel route dns a1b2c3d4-e5f6-7890-abcd-ef1234567890 superset.mydomain.com
```

✅ 이 명령어가 자동으로 Cloudflare DNS에 CNAME 레코드를 생성합니다.

**무료 도메인 사용 시 이 단계는 건너뛰세요.**

---

### 1-7. Tunnel 실행

#### 방법 1: 직접 실행 (테스트용)

```powershell
cloudflared tunnel run superset-tunnel
```

✅ 정상 작동하면 다음과 같은 메시지가 보입니다:
```
INFO Connection established...
INFO Each HA connection's tunnel IDs: map[0:...]
```

이제 브라우저에서 `https://superset.yourdomain.com` (또는 `https://superset-<TUNNEL_ID>.trycloudflare.com`)으로 접속하면 Superset이 보입니다!

#### 방법 2: Windows 서비스로 등록 (자동 시작)

**PowerShell 관리자 모드에서:**

```powershell
# 서비스 설치
cloudflared service install

# 서비스 시작
Start-Service cloudflared

# 서비스 상태 확인
Get-Service cloudflared
```

✅ 이제 컴퓨터가 재부팅되어도 Tunnel이 자동으로 시작됩니다.

**서비스 중지:**
```powershell
Stop-Service cloudflared
```

**서비스 제거:**
```powershell
cloudflared service uninstall
```

---

### 1-8. 무료 Cloudflare 도메인 사용 (가장 간단한 방법)

도메인이 없거나 빠르게 테스트하고 싶다면:

```powershell
# config.yml 없이 바로 실행 (임시 무료 도메인 생성)
cloudflared tunnel --url http://localhost:8088
```

**출력 예시:**
```
INFO +--------------------------------------------------------------------------------------------+
INFO |  Your quick Tunnel has been created! Visit it at (it may take some time to be reachable):  |
INFO |  https://randomly-generated-name.trycloudflare.com                                         |
INFO +--------------------------------------------------------------------------------------------+
```

⚠️ **주의:** 이 방법은 Cloudflared를 종료하면 URL이 사라집니다. 영구적으로 사용하려면 위의 Tunnel 생성 방법을 사용하세요.

---

## 2. Superset 설정 업데이트

Cloudflare Tunnel로 생성된 도메인을 Superset 설정에 추가해야 합니다.

### 2-1. superset_config.py 수정

`superset_config.py` 파일을 열고 다음 섹션을 수정합니다:

```python
# CORS 설정 - Cloudflare 도메인 추가
CORS_OPTIONS = {
    "supports_credentials": True,
    "allow_headers": ["*"],
    "resources": ["*"],
    "origins": [
        "http://localhost:3000",    # React dev 서버
        "http://10.80.86.78:3000",  # 외부 PC
        "http://10.80.86.78",       
        "http://10.80.86.78:8088",  
        # ↓ Cloudflare 도메인 추가
        "https://superset.yourdomain.com",  # 본인 도메인
        # 또는
        "https://superset-<TUNNEL_ID>.trycloudflare.com",  # 무료 도메인
    ],
}

# X-Frame-Options 설정 - Cloudflare 도메인 추가
TALISMAN_CONFIG = {
    "content_security_policy": {
        "frame-ancestors": [
            "'self'",
            "http://localhost:3000",
            "http://10.80.86.78:3000",
            "http://10.80.86.78",
            "http://10.80.86.78:8088",
            # ↓ Cloudflare 도메인 추가
            "https://superset.yourdomain.com",
            # 또는
            "https://superset-<TUNNEL_ID>.trycloudflare.com",
        ],
    },
    "force_https": True,  # ← HTTPS 사용하므로 True로 변경
}

# 세션 쿠키 설정 - HTTPS 사용
SESSION_COOKIE_SECURE = True  # ← HTTPS 사용하므로 True로 변경
```

### 2-2. Docker 재시작

```powershell
# Superset 재시작
docker-compose restart superset superset-worker superset-worker-beat
```

---

## 3. 대시보드 생성 및 공유

### 3-1. Superset 접속

브라우저에서 Cloudflare Tunnel 도메인으로 접속:
```
https://superset.yourdomain.com
```

**로그인:**
- Username: `admin`
- Password: `admin`

### 3-2. Public 역할 권한 설정

외부에서 대시보드를 볼 수 있도록 Public 역할에 권한을 부여합니다.

1. **Settings > List Roles** 이동
2. **Public** 역할 편집 (연필 아이콘 클릭)
3. **Permissions** 탭에서 다음 권한 추가:

```
✓ can read on Chart
✓ can read on Dataset
✓ can read on Dashboard
✓ can read on DashboardPermalinkRestApi
✓ can get embedded on Dashboard
✓ can explore on Superset
✓ can slice on Superset
✓ can csv on Superset
✓ can dashboard on Superset
✓ can dashboard permalink on Superset
✓ can explore json on Superset
✓ menu access on Dashboards
✓ all datasource access on all_datasource_access
```

4. **Save** 클릭

### 3-3. 데이터베이스 연결 (MariaDB 예시)

1. **Settings > Database Connections** 이동
2. **+ Database** 클릭
3. **Other** 선택
4. **SQLALCHEMY URI** 입력:
   ```
   mysql+mysqldb://dslab:1q2w3e4r@117.16.251.24:13306/inudb
   ```
5. **Connect** 클릭
6. **Finish** 클릭

### 3-4. 대시보드 생성

1. **Dashboards > + Dashboard** 클릭
2. 대시보드 이름 입력 (예: "Sales Dashboard")
3. **Save** 클릭
4. **+ Create a new chart** 클릭하여 차트 추가
5. 차트를 대시보드에 배치

### 3-5. 대시보드 공개 설정

1. 대시보드 편집 페이지에서 **...** 메뉴 클릭
2. **Draft** → **Published** 변경
3. **Save** 클릭

### 3-6. URL Slug 설정 (선택사항)

깔끔한 URL을 원하면:

1. 대시보드 편집 페이지에서 **Properties** 클릭
2. **URL slug** 입력 (예: `sales`)
3. **Save** 클릭

이제 다음 URL로 접근 가능:
```
https://superset.yourdomain.com/superset/dashboard/sales/
```

---

## 4. 대시보드 임베딩 링크 생성

### 4-1. iframe 방식 (가장 간단)

**일반 URL:**
```
https://superset.yourdomain.com/superset/dashboard/1/
```

**임베딩용 URL (메뉴 숨김):**
```
https://superset.yourdomain.com/superset/dashboard/1/?standalone=true
```

**React 컴포넌트 예시:**
```tsx
import React from 'react';

const SupersetDashboard: React.FC = () => {
  const dashboardUrl = 'https://superset.yourdomain.com/superset/dashboard/1/?standalone=true';
  
  return (
    <iframe
      src={dashboardUrl}
      width="100%"
      height="800px"
      frameBorder="0"
      title="Superset Dashboard"
    />
  );
};

export default SupersetDashboard;
```

### 4-2. 공개 공유 링크

로그인 없이 누구나 볼 수 있는 링크:

1. Public 역할 권한이 설정되어 있는지 확인 (위 3-2 단계)
2. 브라우저 시크릿 모드에서 다음 URL 접속:
   ```
   https://superset.yourdomain.com/superset/dashboard/1/?standalone=true
   ```
3. 로그인 없이 대시보드가 보이면 성공! ✅

이 링크를 누구에게나 공유할 수 있습니다.

### 4-3. Embedded SDK 방식 (고급)

더 강력한 제어가 필요하면 Embedded SDK를 사용합니다 (자세한 내용은 `REACT_EMBEDDING_GUIDE.md` 참조).

---

## 5. 문제 해결

### 문제 1: "502 Bad Gateway"

**원인:** Superset이 실행 중이지 않음

**해결:**
```powershell
docker-compose ps  # 상태 확인
docker-compose up -d  # 재시작
```

### 문제 2: "Tunnel not found"

**원인:** Tunnel이 실행되지 않음

**해결:**
```powershell
cloudflared tunnel run superset-tunnel
```

### 문제 3: iframe이 표시되지 않음

**원인:** CSP (Content Security Policy) 제한

**해결:** `superset_config.py`의 `TALISMAN_CONFIG`에 임베딩할 사이트 도메인 추가

```python
TALISMAN_CONFIG = {
    "content_security_policy": {
        "frame-ancestors": [
            "'self'",
            "https://your-react-app.com",  # ← 여기 추가
        ],
    },
}
```

### 문제 4: 로그인 화면이 계속 나타남

**원인:** Public 역할 권한이 설정되지 않음

**해결:** 위 3-2 단계의 Public 역할 권한 설정 다시 확인

### 문제 5: HTTPS 인증서 오류

**원인:** Cloudflare가 자동으로 SSL 인증서를 관리하므로 발생하지 않아야 함

**해결:** 
1. Cloudflare Dashboard > SSL/TLS > Overview
2. Encryption mode를 **Full** 또는 **Full (strict)**로 설정

---

## 6. 보안 권장사항

### 6-1. 강력한 SECRET_KEY 설정

```python
# superset_config.py
SECRET_KEY = os.getenv("SECRET_KEY", "YOUR_VERY_STRONG_RANDOM_STRING_HERE")
```

강력한 키 생성:
```python
import secrets
print(secrets.token_urlsafe(50))
```

### 6-2. GUEST_TOKEN_JWT_SECRET 변경

```python
GUEST_TOKEN_JWT_SECRET = os.getenv(
    "GUEST_TOKEN_JWT_SECRET",
    "YOUR_STRONG_JWT_SECRET_HERE"
)
```

### 6-3. Cloudflare Access 설정 (선택사항)

더 강력한 접근 제어가 필요하면 Cloudflare Access를 사용하여 인증을 추가할 수 있습니다:

1. Cloudflare Dashboard > Zero Trust > Access
2. Add an application
3. 이메일, Google 로그인 등으로 추가 보안 레이어 설정

---

## 7. 요약

✅ **완료된 작업:**

1. ✅ Cloudflare Tunnel 설치 및 설정
2. ✅ HTTPS 엔드포인트 생성
3. ✅ Superset 설정 업데이트
4. ✅ Public 역할 권한 설정
5. ✅ 대시보드 생성 및 공개
6. ✅ 임베딩 링크 생성

**최종 공유 링크:**
```
https://superset.yourdomain.com/superset/dashboard/1/?standalone=true
```

이 링크를 누구에게나 공유할 수 있으며, 로그인 없이 대시보드를 볼 수 있습니다! 🎉

---

## 8. 참고 자료

- [Cloudflare Tunnel 공식 문서](https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/)
- [Superset 임베딩 가이드](./REACT_EMBEDDING_GUIDE.md)
- [Cloudflared GitHub](https://github.com/cloudflare/cloudflared)



