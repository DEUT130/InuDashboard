# Superset React 임베딩 가이드

Apache Superset 대시보드를 React 애플리케이션에 임베딩하는 방법을 설명합니다.

## 목차
1. [iframe 방식 (단순)](#iframe-방식)
2. [Embedded SDK 방식 (고급)](#embedded-sdk-방식)
3. [Public 역할 권한 설정](#public-역할-권한-설정)
4. [대시보드 설정](#대시보드-설정)
5. [문제 해결](#문제-해결)

---

## iframe 방식

가장 간단한 방법으로, HTML iframe을 사용하여 대시보드를 임베딩합니다.

### React 컴포넌트 예제

```tsx
import React from 'react';

interface SupersetDashboardProps {
  dashboardId: string;  // 또는 URL_SLUG
  height?: string;
}

const SupersetDashboard: React.FC<SupersetDashboardProps> = ({ 
  dashboardId, 
  height = '800px' 
}) => {
  const supersetUrl = 'http://localhost:8088';
  const dashboardUrl = `${supersetUrl}/superset/dashboard/${dashboardId}/?standalone=true`;

  return (
    <div style={{ width: '100%', height }}>
      <iframe
        src={dashboardUrl}
        width="100%"
        height="100%"
        frameBorder="0"
        style={{ border: 'none' }}
        title="Superset Dashboard"
      />
    </div>
  );
};

export default SupersetDashboard;
```

### 사용 방법

```tsx
import SupersetDashboard from './components/SupersetDashboard';

function App() {
  return (
    <div className="App">
      <h1>내 대시보드</h1>
      <SupersetDashboard dashboardId="1" height="1000px" />
    </div>
  );
}
```

### URL 파라미터

- `?standalone=true` - 메뉴와 헤더 숨김 (필수)
- `?standalone=1` - 위와 동일
- `&show_filters=0` - 필터 숨김
- `&expand_filters=1` - 필터 자동 확장

**예시:**
```
http://localhost:8088/superset/dashboard/1/?standalone=true&show_filters=0
```

---

## Embedded SDK 방식

더 강력한 기능과 세밀한 제어가 필요한 경우 Embedded SDK를 사용합니다.

### 1. 패키지 설치

```bash
npm install @superset-ui/embedded-sdk
# 또는
yarn add @superset-ui/embedded-sdk
```

### 2. Guest Token 생성 (백엔드)

Superset API를 호출하여 Guest Token을 생성해야 합니다.

#### Python 예제 (Flask/FastAPI)

```python
import jwt
import requests
from datetime import datetime, timedelta

SUPERSET_URL = "http://localhost:8088"
GUEST_TOKEN_SECRET = "changeme_this_is_a_secret_key_for_embedded_superset"

def get_guest_token(dashboard_id: str, user_name: str = "Guest"):
    payload = {
        "user": {
            "username": user_name,
            "first_name": "Guest",
            "last_name": "User"
        },
        "resources": [{
            "type": "dashboard",
            "id": dashboard_id
        }],
        "rls": [],  # Row Level Security rules (optional)
        "exp": datetime.utcnow() + timedelta(minutes=5)
    }
    
    token = jwt.encode(payload, GUEST_TOKEN_SECRET, algorithm="HS256")
    return token

# API 엔드포인트 예제
@app.get("/api/superset-token/{dashboard_id}")
def get_token(dashboard_id: str):
    token = get_guest_token(dashboard_id)
    return {"token": token}
```

#### Node.js 예제 (Express)

```javascript
const jwt = require('jsonwebtoken');
const express = require('express');

const GUEST_TOKEN_SECRET = 'changeme_this_is_a_secret_key_for_embedded_superset';

app.get('/api/superset-token/:dashboardId', (req, res) => {
  const { dashboardId } = req.params;
  
  const payload = {
    user: {
      username: 'guest',
      first_name: 'Guest',
      last_name: 'User'
    },
    resources: [{
      type: 'dashboard',
      id: dashboardId
    }],
    rls: [],
    exp: Math.floor(Date.now() / 1000) + (5 * 60) // 5분
  };
  
  const token = jwt.sign(payload, GUEST_TOKEN_SECRET);
  res.json({ token });
});
```

### 3. React 컴포넌트 (Embedded SDK)

```tsx
import React, { useEffect, useRef, useState } from 'react';
import { embedDashboard } from '@superset-ui/embedded-sdk';

interface EmbeddedDashboardProps {
  dashboardId: string;
  height?: string;
}

const EmbeddedDashboard: React.FC<EmbeddedDashboardProps> = ({ 
  dashboardId, 
  height = '800px' 
}) => {
  const containerRef = useRef<HTMLDivElement>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const embed = async () => {
      if (!containerRef.current) return;

      try {
        // 백엔드에서 Guest Token 가져오기
        const response = await fetch(`/api/superset-token/${dashboardId}`);
        const { token } = await response.json();

        // 대시보드 임베딩
        embedDashboard({
          id: dashboardId,
          supersetDomain: 'http://localhost:8088',
          mountPoint: containerRef.current,
          fetchGuestToken: () => Promise.resolve(token),
          dashboardUiConfig: {
            hideTitle: false,
            hideChartControls: false,
            hideTab: false,
          },
        });

        setLoading(false);
      } catch (err) {
        console.error('Failed to embed dashboard:', err);
        setError('대시보드를 로드할 수 없습니다.');
        setLoading(false);
      }
    };

    embed();
  }, [dashboardId]);

  if (loading) return <div>로딩 중...</div>;
  if (error) return <div>오류: {error}</div>;

  return <div ref={containerRef} style={{ width: '100%', height }} />;
};

export default EmbeddedDashboard;
```

---

## Public 역할 권한 설정

대시보드를 임베딩하려면 Public 역할에 적절한 권한을 부여해야 합니다.

### 왜 Public 역할을 사용하나요?

**Public vs Gamma 비교:**

| 항목 | Public | Gamma |
|------|--------|-------|
| 기본 권한 | 거의 없음 (안전) | 많음 (위험) |
| 대시보드 수정 | ❌ 불가 (읽기만) | ✅ 가능 |
| 차트 수정 | ❌ 불가 | ✅ 가능 |
| SQL Lab 접근 | ❌ 불가 | ✅ 가능 |
| DB 직접 쿼리 | ❌ 불가 | ✅ 가능 |
| **임베딩 권장** | ✅ **추천** | ❌ 보안 위험 |

**Public 역할 사용 이유:**
1. 🔒 **최소 권한 원칙** - 필요한 권한만 부여
2. 📖 **읽기 전용** - 데이터 조회만 허용
3. 🛡️ **보안 강화** - 수정/삭제 불가능
4. 🎯 **임베딩 최적화** - iframe/SDK 사용자는 보기만 필요

**Gamma를 사용하면 안 되는 이유:**
- ❌ 익명 사용자가 대시보드를 수정할 수 있음
- ❌ SQL Lab으로 DB에 직접 쿼리 가능 (보안 위험)
- ❌ 민감한 데이터셋에 쓰기 권한
- ❌ 과도한 권한으로 인한 데이터 손상 가능성

### 필수 설정 단계

1. **Superset 관리자로 로그인**
   - URL: http://localhost:8088
   - 계정: admin / admin

2. **Settings > List Roles 이동**

3. **Public 역할 편집**

4. **다음 권한 추가:**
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

5. **저장**

### 고급: 커스텀 역할 생성 (선택사항)

Public 역할 대신 더 세밀한 제어가 필요하면 커스텀 역할을 만들 수 있습니다.

#### 1. 커스텀 역할 생성

1. **Settings > List Roles**
2. **+ (Add a new record)** 클릭
3. 역할 정보 입력:
   - **Name**: `EmbeddedViewerRole`
   - **Description**: `임베딩된 대시보드 읽기 전용 역할`

#### 2. 권한 추가

위의 Public 역할 필수 권한과 동일하게 설정

#### 3. superset_config.py 수정

```python
PUBLIC_ROLE_LIKE = "EmbeddedViewerRole"
AUTH_ROLE_PUBLIC = "EmbeddedViewerRole"
```

#### 4. 추가 제어 예시

**특정 데이터셋만 접근:**
```python
# 커스텀 역할에 특정 데이터셋만 권한 부여
# Settings > List Roles > EmbeddedViewerRole > Edit
# Permissions 탭에서:
# - can read on [특정 Dataset 이름]
```

**대시보드별 접근 제어:**
```python
# DASHBOARD_RBAC 기능 사용
# 각 대시보드 편집 > Access 탭
# - 특정 역할만 접근 가능하도록 설정
```

---

## 대시보드 설정

### 1. 대시보드 공개 상태 설정

대시보드는 **Published** 상태여야 합니다.

1. 대시보드 편집 페이지로 이동
2. 우측 상단 **...** 메뉴 클릭
3. **Draft** → **Published** 변경

### 2. URL Slug 설정 (선택사항)

더 깔끔한 URL을 원하면 URL_SLUG를 설정하세요.

1. 대시보드 편집 페이지
2. **Properties** 클릭
3. **URL slug** 입력 (예: `sales-dashboard`)
4. 저장

이제 다음 URL로 접근 가능:
```
http://localhost:8088/superset/dashboard/sales-dashboard/
```

---

## 문제 해결

### 1. "attempt to write a readonly database" 오류

**원인:** SQLite를 메타데이터 DB로 사용 중 (현재 PostgreSQL로 수정됨)

**해결:** Docker 재시작
```bash
docker-compose down -v
docker-compose up -d
```

### 2. iframe이 표시되지 않음 (X-Frame-Options 오류)

**원인:** CSP (Content Security Policy) 제한

**해결:** `superset_config.py`에서 React 앱 URL 추가 확인
```python
TALISMAN_CONFIG = {
    "content_security_policy": {
        "frame-ancestors": [
            "'self'",
            "http://localhost:3000",  # ← 여기에 React 앱 URL 추가
        ],
    },
}
```

### 3. CORS 오류

**원인:** React 앱이 Superset API를 호출할 때 CORS 차단

**해결:** `superset_config.py`의 CORS_OPTIONS 확인
```python
CORS_OPTIONS = {
    "origins": [
        "http://localhost:3000",  # ← React 앱 URL
    ],
}
```

### 4. 세션/쿠키 문제 (iframe)

**원인:** 브라우저의 SameSite 쿠키 정책

**해결:** 이미 설정됨
```python
SESSION_COOKIE_SAMESITE = "None"
SESSION_COOKIE_SECURE = False  # HTTPS 사용 시 True
```

### 5. MariaDB 연결 실패

**원인:** SQLite 읽기 전용 오류 (현재 수정됨)

**해결:** 
```bash
# PostgreSQL 메타데이터 DB 사용 (이미 설정됨)
docker-compose down -v
docker-compose up -d
```

### 6. Guest Token 생성 실패

**원인:** GUEST_TOKEN_JWT_SECRET 불일치

**확인:**
- `superset_config.py`의 GUEST_TOKEN_JWT_SECRET
- 백엔드 코드의 시크릿 키
- 두 값이 동일해야 함

---

## 다음 단계

1. **Docker 재시작:**
   ```bash
   docker-compose up -d
   ```

2. **MariaDB 연결:**
   - Settings > Database Connections > + Database
   - Other 선택
   - SQLAlchemy URI: `mysql+mysqldb://dslab:1q2w3e4r@117.16.251.24:13306/inudb`

3. **대시보드 생성:**
   - Charts > + Chart
   - Dashboard > + Dashboard

4. **React 앱에서 테스트:**
   - iframe 방식으로 먼저 테스트
   - 작동 확인 후 Embedded SDK로 전환

---

## 참고 자료

- [Superset 공식 문서 - Embedding](https://superset.apache.org/docs/installation/running-on-kubernetes)
- [Superset Embedded SDK](https://github.com/apache/superset/tree/master/superset-embedded-sdk)
- [블로그 참고](https://passwd.tistory.com/entry/Superset-%EB%8C%80%EC%8B%9C%EB%B3%B4%EB%93%9C-iframe-%EC%9E%84%EB%B2%A0%EB%93%9C)

---

## 설정 요약

현재 `superset_config.py`에 다음이 구성되어 있습니다:

✅ PostgreSQL 메타데이터 DB (SQLite 문제 해결)  
✅ CORS 설정 (React 통신)  
✅ X-Frame-Options 허용 (iframe 임베딩)  
✅ Public 역할 활성화  
✅ Embedded SDK 기능 활성화  
✅ Guest Token JWT 설정  
✅ 세션 쿠키 설정 (크로스 도메인)  
✅ CSRF 설정  
✅ 대시보드 RBAC 활성화  

모든 준비가 완료되었습니다! 🎉

