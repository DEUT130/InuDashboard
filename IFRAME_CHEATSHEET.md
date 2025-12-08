# 📋 Superset iframe 링크 치트시트

빠른 참조용 요약

---

## 🔗 기본 링크 형식

```
https://YOUR_DOMAIN/superset/dashboard/ID_OR_SLUG/?standalone=true
```

**예시:**
```
https://superset.yourdomain.com/superset/dashboard/1/?standalone=true
https://abc123.trycloudflare.com/superset/dashboard/sales/?standalone=true
```

---

## 📊 대시보드 ID 확인

1. Superset에서 대시보드 열기
2. URL 확인: `.../superset/dashboard/1/` ← 이 숫자가 ID
3. 또는 **Dashboards** 목록에서 확인

---

## 🎛️ URL 파라미터

| 파라미터 | 설명 | 예시 |
|---------|------|------|
| `?standalone=true` | 메뉴/헤더 숨김 ⭐ | `?standalone=true` |
| `&show_filters=0` | 필터 숨김 | `&show_filters=0` |
| `&expand_filters=1` | 필터 자동 확장 | `&expand_filters=1` |
| `&refresh_interval=300` | 자동 새로고침 (초) | `&refresh_interval=300` |

**조합 예:**
```
?standalone=true&show_filters=0&refresh_interval=60
```

---

## 💻 HTML 기본

```html
<iframe 
    src="https://superset.yourdomain.com/superset/dashboard/1/?standalone=true"
    width="100%"
    height="800px"
    frameborder="0"
    title="Dashboard"
></iframe>
```

---

## ⚛️ React 기본

```tsx
const SupersetDashboard = ({ dashboardId }: { dashboardId: string }) => (
  <iframe
    src={`https://superset.yourdomain.com/superset/dashboard/${dashboardId}/?standalone=true`}
    width="100%"
    height="800px"
    frameBorder="0"
    title="Dashboard"
  />
);

// 사용
<SupersetDashboard dashboardId="1" />
```

---

## 🔐 필수 설정

### 1. Public 역할 권한

**Settings > List Roles > Public** 에서 추가:

```
✓ can read on Dashboard
✓ can read on Chart  
✓ can read on Dataset
✓ can dashboard on Superset
✓ all datasource access on all_datasource_access
```

### 2. superset_config.py

```python
# iframe을 사용할 사이트 추가
TALISMAN_CONFIG = {
    "content_security_policy": {
        "frame-ancestors": [
            "'self'",
            "https://your-website.com",  # 여기 추가
        ],
    },
}
```

---

## ✅ 테스트

1. 시크릿 모드에서 링크 열기
2. 로그인 없이 대시보드가 보이면 성공! ✅

---

## 🚀 완전한 예제

**현재 상황:**
- Cloudflare Tunnel 도메인: `https://abc123.trycloudflare.com`
- 대시보드 ID: `1`

**생성된 링크:**
```
https://abc123.trycloudflare.com/superset/dashboard/1/?standalone=true
```

**HTML 코드:**
```html
<iframe 
    src="https://abc123.trycloudflare.com/superset/dashboard/1/?standalone=true"
    width="100%"
    height="800px"
    frameborder="0"
></iframe>
```

**React 코드:**
```tsx
<iframe
  src="https://abc123.trycloudflare.com/superset/dashboard/1/?standalone=true"
  width="100%"
  height="800px"
  frameBorder="0"
/>
```

이 링크를 누구에게나 공유 가능! 🎉

---

## 📚 상세 가이드

- [전체 iframe 가이드](./DASHBOARD_IFRAME_LINKS.md)
- [Cloudflare 설정](./CLOUDFLARE_TUNNEL_SETUP.md)
- [React 임베딩](./REACT_EMBEDDING_GUIDE.md)



