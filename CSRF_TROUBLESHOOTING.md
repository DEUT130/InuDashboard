# CSRF 토큰 오류 해결 가이드

"4000 bad request: the CSRF session token is missing" 오류 해결 방법

---

## ⚠️ 문제 원인

iframe에서 크로스 도메인으로 Superset을 사용할 때 브라우저가 제3자 쿠키를 차단하여 발생합니다.

```
https://inu-dashboard.netlify.app (부모 사이트)
    └─ iframe → https://configure-nebraska-handed-rent.trycloudflare.com (Superset)
                ❌ 브라우저가 쿠키 차단
```

---

## ✅ 해결 방법 (우선순위 순)

### 방법 1: 브라우저 쿠키 설정 변경 (권장) ⭐

**Chrome/Edge:**
1. 설정 → 개인정보 및 보안 → 쿠키 및 기타 사이트 데이터
2. "모든 쿠키 허용" 선택
3. 또는 "사이트에서 타사 쿠키를 사용하도록 허용"에 추가:
   ```
   [*.]trycloudflare.com
   [*.]netlify.app
   ```

**Firefox:**
1. 설정 → 개인 정보 및 보안
2. 향상된 추적 방지 기능 → 사용자 정의
3. "쿠키" → "교차 사이트 추적 쿠키" 선택

---

### 방법 2: 현재 적용된 Superset 설정

`superset_config.py`에 이미 적용됨:

```python
# 세션 쿠키 설정
SESSION_COOKIE_SAMESITE = "None"  # iframe 크로스 도메인 허용
SESSION_COOKIE_SECURE = True      # HTTPS 필수

# CSRF exempt 리스트
WTF_CSRF_EXEMPT_LIST = [
    "superset.views.core.log",
    "superset.views.base.api.datasources",
    "superset.charts.api",
    "superset.dashboards.api",
]
```

---

### 방법 3: CSRF 완전 비활성화 (개발 환경만!)

**⚠️ 주의: 프로덕션에서는 절대 사용하지 마세요!**

개발/테스트 목적으로만 사용:

```python
# superset_config.py
WTF_CSRF_ENABLED = False  # ← True에서 False로 변경
```

적용 후 Docker 재시작:
```powershell
docker-compose restart superset
```

---

### 방법 4: iframe에 allow 속성 추가

```tsx
<iframe
  src="https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/1/?standalone=true"
  width="100%"
  height="800px"
  frameBorder="0"
  allow="cross-origin"              // ← 추가
  sandbox="allow-same-origin allow-scripts allow-forms"  // ← 추가
  title="Dashboard"
/>
```

---

## 🧪 테스트 체크리스트

문제 해결을 위해 순서대로 확인하세요:

- [ ] 브라우저 캐시 완전 삭제 (Ctrl + Shift + Delete)
- [ ] 브라우저 쿠키 설정 변경
- [ ] 시크릿 모드에서 테스트
- [ ] Docker 컨테이너 재시작 확인 (`docker-compose ps`)
- [ ] 개발자 도구 콘솔 확인 (F12)
- [ ] 네트워크 탭에서 쿠키가 전송되는지 확인

---

## 🔍 디버깅 방법

### 1. 브라우저 개발자 도구 (F12)

**Application 탭:**
1. Storage → Cookies
2. `https://configure-nebraska-handed-rent.trycloudflare.com` 확인
3. `session` 쿠키가 있는지 확인
4. 쿠키 속성 확인:
   - `SameSite: None`
   - `Secure: true`

**Console 탭:**
- CSRF 관련 오류 메시지 확인

**Network 탭:**
1. 실패한 요청 찾기
2. Headers → Request Headers
3. `Cookie` 헤더가 있는지 확인

---

### 2. Superset 로그 확인

```powershell
# Superset 컨테이너 로그 확인
docker-compose logs superset | Select-String -Pattern "CSRF"

# 실시간 로그
docker-compose logs -f superset
```

---

## 🎯 각 환경별 권장 설정

### 개발 환경 (localhost)

```python
# superset_config.py
SESSION_COOKIE_SAMESITE = "None"
SESSION_COOKIE_SECURE = False   # HTTP 사용 시
WTF_CSRF_ENABLED = False        # 테스트 시에만
```

### 프로덕션 환경 (HTTPS)

```python
# superset_config.py
SESSION_COOKIE_SAMESITE = "None"
SESSION_COOKIE_SECURE = True    # HTTPS 필수
WTF_CSRF_ENABLED = True         # 보안 유지
WTF_CSRF_EXEMPT_LIST = [
    "superset.views.core.log",
    "superset.views.base.api.datasources",
    "superset.charts.api",
    "superset.dashboards.api",
]
```

---

## 🔐 보안 권장사항

### CSRF를 비활성화하지 않는 이유

❌ **CSRF 비활성화의 위험성:**
- Cross-Site Request Forgery 공격에 취약
- 악의적인 사이트에서 사용자 권한으로 요청 가능
- 데이터 수정/삭제 위험

✅ **대신 사용할 방법:**
1. 브라우저 쿠키 설정 변경
2. CSRF exempt 리스트 사용
3. Public 역할로 제한된 권한만 제공
4. Row Level Security (RLS) 적용

---

## 📚 추가 정보

### 관련 Superset 설정

```python
# 전체 설정 예시
ENABLE_CORS = True
CORS_OPTIONS = {
    "supports_credentials": True,
    "allow_headers": ["*"],
    "resources": ["*"],
    "origins": ["https://inu-dashboard.netlify.app"],
}

TALISMAN_CONFIG = {
    "content_security_policy": {
        "frame-ancestors": ["https://inu-dashboard.netlify.app"],
    },
    "force_https": True,
}

SESSION_COOKIE_SAMESITE = "None"
SESSION_COOKIE_SECURE = True
SESSION_COOKIE_HTTPONLY = True

WTF_CSRF_ENABLED = True
WTF_CSRF_EXEMPT_LIST = [
    "superset.views.core.log",
    "superset.views.base.api.datasources",
    "superset.charts.api",
    "superset.dashboards.api",
]
```

---

## 🆘 그래도 안 되면

1. **브라우저 변경 테스트** - Chrome/Edge/Firefox에서 각각 테스트
2. **VPN/프록시 비활성화**
3. **확장 프로그램 비활성화** (광고 차단기 등)
4. **Superset 버전 확인** - 최신 버전 사용 권장
5. **GitHub Issues 검색** - 유사한 문제 찾기

---

## 📞 도움 요청 시 제공할 정보

1. 브라우저 종류 및 버전
2. Superset 버전 (`docker-compose exec superset superset version`)
3. 브라우저 콘솔 오류 메시지 (F12)
4. Network 탭의 실패한 요청 헤더
5. `superset_config.py`의 관련 설정

---

## ✅ 요약

**가장 효과적인 해결 순서:**

1. 🌐 브라우저 쿠키 설정 → "모든 쿠키 허용"
2. 🧹 브라우저 캐시 완전 삭제
3. 🔄 Docker 재시작
4. 🧪 시크릿 모드에서 테스트
5. ⚙️ (최후) CSRF 비활성화 (개발 환경만)

이 순서대로 시도하면 대부분 해결됩니다! 🎉



