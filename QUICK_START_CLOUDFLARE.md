# 🚀 Superset 외부 공개 빠른 시작 가이드

Cloudflare Tunnel로 로컬 Superset을 5분 안에 HTTPS 외부 공개하기

## ⚡ 초간단 방법 (추천)

가장 빠르게 테스트하려면 이 방법을 사용하세요:

### 1. Cloudflared 설치 (한 번만)

**PowerShell 관리자 모드에서:**
```powershell
# 다운로드 및 설치
Invoke-WebRequest -Uri "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe" -OutFile "$env:USERPROFILE\Downloads\cloudflared.exe"

Move-Item "$env:USERPROFILE\Downloads\cloudflared.exe" "C:\Windows\System32\cloudflared.exe"

# 설치 확인
cloudflared --version
```

### 2. Superset 시작

```powershell
# Superset이 실행 중인지 확인
docker-compose ps

# 실행 중이 아니면 시작
docker-compose up -d
```

### 3. Cloudflare Tunnel 시작 (임시 도메인)

```powershell
# 임시 무료 HTTPS 도메인 생성
cloudflared tunnel --url http://localhost:8088
```

**출력 예시:**
```
INFO +--------------------------------------------------------------------------------------------+
INFO |  Your quick Tunnel has been created! Visit it at (it may take some time to be reachable):  |
INFO |  https://randomly-generated-name.trycloudflare.com                                         |
INFO +--------------------------------------------------------------------------------------------+
```

✅ **완료!** 위에 표시된 URL을 복사하여 누구에게나 공유할 수 있습니다!

### 4. Public 역할 권한 설정 (중요!)

외부에서 로그인 없이 대시보드를 보려면:

1. Superset에 admin으로 로그인: `https://your-tunnel-url.trycloudflare.com`
2. **Settings > List Roles** 이동
3. **Public** 역할 편집 (연필 아이콘)
4. **Permissions** 탭에서 다음 권한 추가:
   ```
   ✓ can read on Chart
   ✓ can read on Dataset
   ✓ can read on Dashboard
   ✓ can get embedded on Dashboard
   ✓ can explore on Superset
   ✓ can dashboard on Superset
   ✓ all datasource access on all_datasource_access
   ```
5. **Save** 클릭

### 5. 대시보드 공유

이제 다음과 같은 링크를 공유할 수 있습니다:

**일반 링크:**
```
https://your-tunnel-url.trycloudflare.com/superset/dashboard/1/
```

**임베딩용 링크 (메뉴 숨김):**
```
https://your-tunnel-url.trycloudflare.com/superset/dashboard/1/?standalone=true
```

---

## 🔧 영구 도메인 사용 (프로덕션)

임시 도메인은 `cloudflared`를 종료하면 사라집니다. 영구적으로 사용하려면:

### 1. Cloudflare 로그인

```powershell
cloudflared tunnel login
```

브라우저가 열리면 Cloudflare 계정으로 로그인

### 2. Tunnel 생성

```powershell
cloudflared tunnel create superset-tunnel
```

출력된 **TUNNEL_ID**를 메모하세요!

### 3. 설정 파일 생성

`C:\Users\dslab\.cloudflared\config.yml` 파일 생성:

```yaml
tunnel: YOUR_TUNNEL_ID  # 위에서 받은 ID
credentials-file: C:\Users\dslab\.cloudflared\YOUR_TUNNEL_ID.json

ingress:
  # 옵션 1: 본인 도메인 사용
  - hostname: superset.yourdomain.com
    service: http://localhost:8088
  
  # 옵션 2: 무료 Cloudflare 도메인 사용
  # - hostname: superset-YOUR_TUNNEL_ID.trycloudflare.com
  #   service: http://localhost:8088
  
  - service: http_status:404
```

### 4. DNS 라우팅 (본인 도메인 사용 시만)

```powershell
cloudflared tunnel route dns YOUR_TUNNEL_ID superset.yourdomain.com
```

### 5. Tunnel 실행

**테스트용:**
```powershell
cloudflared tunnel run superset-tunnel
```

**Windows 서비스로 등록 (자동 시작):**
```powershell
cloudflared service install
Start-Service cloudflared
```

### 6. Superset 설정 업데이트

`superset_config.py` 파일에서 주석 해제하고 도메인 변경:

```python
CORS_OPTIONS = {
    "origins": [
        # ... 기존 설정 ...
        "https://superset.yourdomain.com",  # ← 주석 해제하고 본인 도메인으로 변경
    ],
}

TALISMAN_CONFIG = {
    "content_security_policy": {
        "frame-ancestors": [
            # ... 기존 설정 ...
            "https://superset.yourdomain.com",  # ← 주석 해제하고 본인 도메인으로 변경
        ],
    },
    "force_https": True,  # ← True로 변경
}

SESSION_COOKIE_SECURE = True  # ← True로 변경
```

### 7. Docker 재시작

```powershell
docker-compose restart superset superset-worker superset-worker-beat
```

---

## 📱 React 앱에 임베딩

### iframe 방식

```tsx
const SupersetDashboard = () => {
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
```

### Embedded SDK 방식

더 강력한 기능이 필요하면 `REACT_EMBEDDING_GUIDE.md` 참조

---

## 🛑 문제 해결

### Q: "502 Bad Gateway" 오류

**A:** Superset이 실행 중인지 확인
```powershell
docker-compose ps
docker-compose up -d
```

### Q: 로그인 화면이 계속 나타남

**A:** Public 역할 권한 설정 확인 (위 4단계)

### Q: iframe이 표시되지 않음

**A:** `superset_config.py`의 `TALISMAN_CONFIG`에 임베딩할 사이트 도메인 추가

### Q: Tunnel이 느리거나 연결이 끊김

**A:** Cloudflare Tunnel은 무료이지만 프로덕션 용도로는 권장하지 않습니다. 실제 서비스에는 별도 서버와 도메인을 사용하세요.

---

## 📚 추가 자료

- 📖 [상세 가이드](./CLOUDFLARE_TUNNEL_SETUP.md)
- 🔧 [자동 설정 스크립트](./setup-cloudflare-tunnel.ps1)
- ⚛️ [React 임베딩 가이드](./REACT_EMBEDDING_GUIDE.md)

---

## ✅ 체크리스트

설정이 완료되었는지 확인하세요:

- [ ] Cloudflared 설치됨
- [ ] Cloudflare Tunnel 생성 및 실행 중
- [ ] Superset이 Docker에서 실행 중
- [ ] Public 역할 권한 설정됨
- [ ] 외부 URL로 Superset 접속 가능
- [ ] (선택) `superset_config.py`에 Tunnel 도메인 추가됨
- [ ] 대시보드가 Published 상태
- [ ] 공유 링크로 대시보드 접근 가능

모든 항목이 체크되면 준비 완료! 🎉



