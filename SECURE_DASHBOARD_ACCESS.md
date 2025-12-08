# 🔒 특정 대시보드만 공개하는 안전한 설정

Public 역할에 `can explore` 권한을 주면 **모든 대시보드/차트에 접근 가능**합니다.
특정 대시보드만 공개하려면 DASHBOARD_RBAC을 사용해야 합니다.

---

## 🎯 권장 설정: 커스텀 역할 + DASHBOARD_RBAC

### 전체 흐름

```
1. DashboardViewer 역할 생성
2. 최소 권한만 부여 (explore 제외)
3. 특정 대시보드에만 이 역할 할당
4. superset_config.py 수정
5. Docker 재시작
```

---

## 📋 상세 설정 단계

### Step 1: DashboardViewer 역할 생성

1. **admin으로 로그인**
   ```
   https://configure-nebraska-handed-rent.trycloudflare.com
   admin / admin
   ```

2. **Settings > List Roles** 클릭

3. **+** (Add a new record) 버튼 클릭

4. 역할 정보 입력:
   ```
   Name: DashboardViewer
   Description: 특정 대시보드 읽기 전용 역할
   ```

5. **Save** 클릭

---

### Step 2: 최소 권한 부여

방금 생성한 **DashboardViewer** 역할을 다시 편집합니다.

#### **Permissions** 탭에서 다음만 추가:

```
✅ 필수 권한 (이것만!)
✓ can read on Dashboard
✓ can read on Chart
✓ can read on Dataset
✓ can dashboard on Superset
✓ can slice on Superset
✓ all datasource access on all_datasource_access
✓ can get embedded on Dashboard
✓ can read on DashboardPermalinkRestApi

❌ 절대 추가하지 말 것
✗ can explore on Superset         # 모든 차트 접근!
✗ can explore json on Superset    # 모든 차트 데이터 조회!
✗ menu access on Dashboards       # 대시보드 목록 보기
✗ can write on Dashboard          # 수정 권한
```

**Save** 클릭

---

### Step 3: 특정 대시보드에 역할 할당

#### 3-1. 공개하려는 대시보드 편집

1. **Dashboards** 메뉴 클릭
2. 공개하려는 대시보드 찾기 (예: 대시보드 ID 1)
3. **Actions** → **Edit dashboard** (연필 아이콘)

#### 3-2. Properties 설정

1. 우측 상단 **...** (세 점) 메뉴 클릭
2. **Properties** 선택

#### 3-3. Access 탭에서 역할 추가

1. **Access** 탭 클릭
2. **Roles** 섹션 찾기
3. 검색창에 `DashboardViewer` 입력
4. 선택하여 추가
5. **Save** 클릭

---

### Step 4: superset_config.py 확인

✅ 이미 수정됨:
```python
PUBLIC_ROLE_LIKE = "DashboardViewer"
AUTH_ROLE_PUBLIC = "DashboardViewer"
```

---

### Step 5: Docker 재시작

```powershell
docker-compose restart superset superset-worker superset-worker-beat
```

대기 (약 30초):
```powershell
Start-Sleep -Seconds 30
docker-compose ps superset
```

`(healthy)` 상태 확인

---

## 🧪 테스트

### 시크릿 모드 테스트

**1. 허용된 대시보드 (예: ID 1)**
```
https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/1/?standalone=true
```
✅ **예상 결과:** 로그인 없이 대시보드 보임

**2. 다른 대시보드 (예: ID 2)**
```
https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/2/?standalone=true
```
❌ **예상 결과:** 로그인 화면 또는 권한 없음 메시지

---

## 🔐 보안 비교

### ❌ 잘못된 설정 (위험!)

```python
# Public 역할에 explore 권한 부여
Permissions:
  ✓ can explore on Superset         # ← 위험!
  ✓ can explore json on Superset    # ← 위험!
  ✓ menu access on Dashboards       # ← 위험!
```

**문제점:**
- 모든 대시보드 목록 보임
- 모든 차트 접근 가능
- URL만 알면 다른 대시보드도 열람 가능

---

### ✅ 올바른 설정 (안전)

```python
# DashboardViewer 역할 + DASHBOARD_RBAC
Permissions:
  ✓ can read on Dashboard
  ✓ can slice on Superset
  ✗ can explore on Superset         # ← 제거!
  ✗ menu access on Dashboards       # ← 제거!

+ 대시보드별 Access 제어:
  Dashboard ID 1: DashboardViewer 역할 추가 ✓
  Dashboard ID 2: 역할 없음 (접근 불가) ✗
```

**효과:**
- DashboardViewer는 명시적으로 허용된 대시보드만 접근
- 다른 대시보드는 URL을 알아도 접근 불가
- 대시보드 목록도 보이지 않음

---

## 📊 권한 비교표

| 권한 | Public (기본) | DashboardViewer (권장) | 효과 |
|------|--------------|----------------------|------|
| `can read on Dashboard` | ✓ | ✓ | 대시보드 메타데이터 읽기 |
| `can explore on Superset` | ✓ | ❌ | **모든 차트 접근 제어** |
| `can explore json on Superset` | ✓ | ❌ | **모든 차트 데이터 차단** |
| `menu access on Dashboards` | ✓ | ❌ | **대시보드 목록 숨김** |
| DASHBOARD_RBAC | 사용 안 함 | ✅ 사용 | **대시보드별 접근 제어** |

---

## 🎯 여러 대시보드 공개하기

### 시나리오: 대시보드 1, 3, 5만 공개

각 대시보드마다 **Properties → Access → Roles**에서 `DashboardViewer` 추가:

1. **Dashboard 1**: DashboardViewer 추가 ✓
2. **Dashboard 2**: 추가 안 함 (비공개) ✗
3. **Dashboard 3**: DashboardViewer 추가 ✓
4. **Dashboard 4**: 추가 안 함 (비공개) ✗
5. **Dashboard 5**: DashboardViewer 추가 ✓

결과:
- DashboardViewer 역할: 1, 3, 5번만 접근 가능
- 2, 4번: 로그인 필요 또는 권한 없음

---

## 🚨 문제 해결

### 문제 1: DashboardViewer 역할로도 로그인 화면이 뜸

**원인:** 대시보드의 Access 탭에 역할이 추가되지 않음

**해결:**
1. 대시보드 편집
2. Properties → Access 탭
3. Roles에 `DashboardViewer` 추가
4. Save

### 문제 2: "You don't have permission" 오류

**원인:** DashboardViewer 역할에 필요한 권한 누락

**해결:** Step 2의 필수 권한 모두 추가했는지 확인

### 문제 3: 다른 대시보드도 접근됨

**원인:** `can explore on Superset` 권한이 있음

**해결:**
1. Settings → List Roles → DashboardViewer
2. Permissions 탭
3. `can explore on Superset` 제거
4. Save

---

## 🔄 Public 역할로 되돌리기

커스텀 역할 대신 Public 역할을 다시 사용하려면:

### superset_config.py 수정
```python
# PUBLIC_ROLE_LIKE = "DashboardViewer"
# AUTH_ROLE_PUBLIC = "DashboardViewer"

PUBLIC_ROLE_LIKE = "Public"
AUTH_ROLE_PUBLIC = "Public"
```

### Docker 재시작
```powershell
docker-compose restart superset
```

**주의:** Public 역할은 모든 대시보드에 접근 가능!

---

## 📝 체크리스트

설정이 완료되면 다음을 확인하세요:

- [ ] DashboardViewer 역할 생성됨
- [ ] DashboardViewer에 최소 권한만 부여 (explore 제외)
- [ ] 공개할 대시보드의 Access 탭에 역할 추가
- [ ] superset_config.py에서 `PUBLIC_ROLE_LIKE = "DashboardViewer"` 설정
- [ ] Docker 재시작 완료
- [ ] 시크릿 모드에서 허용된 대시보드만 접근 가능
- [ ] 다른 대시보드는 접근 불가 확인

---

## 💡 추가 보안 팁

### Tip 1: Row Level Security (RLS)

데이터 수준에서 필터링:
```sql
-- 특정 부서 데이터만 보이도록
WHERE department = 'Sales'
```

### Tip 2: URL Slug 사용

대시보드 ID 대신 의미 있는 slug 사용:
```
/superset/dashboard/sales-report/
```

ID 노출을 방지하여 다른 대시보드 추측 방지

### Tip 3: 정기 권한 검토

월 1회 각 역할의 권한 검토 권장

---

## ✅ 최종 확인

모든 설정 후:

**1. 허용된 대시보드**
```
✓ 시크릿 모드에서 로그인 없이 접근 가능
✓ iframe에서 정상 표시
✓ 필터 조작 가능
✓ 차트 데이터 표시
```

**2. 비허용 대시보드**
```
✓ 로그인 화면 또는 권한 없음 메시지
✓ URL을 알아도 접근 불가
✓ 대시보드 목록에도 나타나지 않음
```

설정 완료! 🎉



