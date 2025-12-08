# Public 역할 권한 설정 가이드

## 📋 최소 권한 체크리스트

### 설정 위치
**Settings > List Roles > Public > Permissions**

### ✅ 체크해야 할 권한 (복사하여 사용)

```
대시보드 기본 (필수)
□ can read on Dashboard
□ can dashboard on Superset
□ can get embedded on Dashboard

차트 기본 (필수)
□ can read on Chart
□ can slice on Superset
□ can explore on Superset
□ can explore json on Superset

데이터셋 (필수)
□ can read on Dataset
□ all datasource access on all_datasource_access

필터 기능
□ can read on DashboardFilterStateRestApi
□ can read on DashboardPermalinkRestApi

내보내기 (선택)
□ can csv on Superset
□ can excel on Superset

메뉴 (선택)
□ menu access on Dashboards
```

---

## 🔍 권한 설정 단계별 가이드

### 1단계: Superset 관리자 로그인
```
URL: https://configure-nebraska-handed-rent.trycloudflare.com
계정: admin / admin
```

### 2단계: 역할 관리 페이지 이동
1. 우측 상단 **Settings** 클릭
2. **List Roles** 선택

### 3단계: Public 역할 편집
1. **Public** 역할 찾기
2. 연필 아이콘 (Edit) 클릭
3. **Permissions** 탭 클릭

### 4단계: 권한 추가
1. 검색창에 권한 이름 입력
   - 예: "can read on Dashboard"
2. 체크박스 선택
3. 위 체크리스트의 모든 항목 추가

### 5단계: 저장
1. **Save** 버튼 클릭
2. 브라우저 새로고침

---

## 🧪 테스트 방법

### 방법 1: 시크릿 모드 테스트
1. 시크릿 모드 창 열기
2. 대시보드 URL 접속:
   ```
   https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/1/?standalone=true
   ```
3. 로그인 없이 대시보드가 보이면 ✅

### 방법 2: iframe 테스트
```html
<!DOCTYPE html>
<html>
<head><title>Test</title></head>
<body>
    <iframe 
        src="https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/1/?standalone=true"
        width="100%"
        height="800px"
        frameborder="0"
    ></iframe>
</body>
</html>
```

### 예상 동작
✅ **가능한 작업:**
- 대시보드 보기
- 차트 보기
- 필터 조작
- 데이터 새로고침
- CSV/Excel 다운로드 (권한 부여 시)

❌ **불가능한 작업:**
- 대시보드 편집
- 차트 편집
- 새 차트 생성
- SQL Lab 접근
- 데이터셋 수정

---

## 🔐 보안 체크리스트

### ✅ 안전한 설정
- [ ] Public 역할에 read 권한만 부여됨
- [ ] write, delete 권한이 없음
- [ ] SQL Lab 접근 권한이 없음
- [ ] 데이터베이스 직접 접근 권한이 없음

### ⚠️ 위험 신호
- [ ] `can write on Dashboard` 권한이 있다 → 제거 필요
- [ ] `can sqllab on Superset` 권한이 있다 → 제거 필요
- [ ] `all database access` 권한이 있다 → 제거 필요

---

## 📊 권한 레벨 비교

| 작업 | Public (읽기 전용) | Gamma (일반 사용자) | Admin |
|------|-------------------|-------------------|-------|
| 대시보드 보기 | ✅ | ✅ | ✅ |
| 대시보드 편집 | ❌ | ✅ | ✅ |
| 차트 보기 | ✅ | ✅ | ✅ |
| 차트 편집 | ❌ | ✅ | ✅ |
| 필터 사용 | ✅ | ✅ | ✅ |
| SQL Lab | ❌ | ✅ | ✅ |
| 사용자 관리 | ❌ | ❌ | ✅ |

---

## 🎯 특수 케이스

### 케이스 1: 특정 대시보드만 공개
DASHBOARD_RBAC 기능 사용:
1. **Feature Flags**에 `DASHBOARD_RBAC: True` 확인
2. 대시보드 편집 > **Access** 탭
3. **Public** 역할 추가

### 케이스 2: 특정 데이터셋만 공개
1. Settings > List Roles > Public
2. **Permissions** 탭
3. `all datasource access` 제거
4. 특정 데이터셋에 대해서만:
   - `can read on [Dataset명]` 추가

### 케이스 3: 커스텀 읽기 전용 역할
Public 대신 새 역할 생성:
1. Settings > List Roles > **+** (Add)
2. 이름: `ReadOnlyViewer`
3. 위 권한 리스트 동일하게 적용
4. `superset_config.py`:
   ```python
   PUBLIC_ROLE_LIKE = "ReadOnlyViewer"
   AUTH_ROLE_PUBLIC = "ReadOnlyViewer"
   ```

---

## 🛠️ 문제 해결

### 문제 1: 대시보드가 안 보임
**원인:** 권한 부족

**해결:**
```
can read on Dashboard
can dashboard on Superset
all datasource access on all_datasource_access
```
모두 있는지 확인

### 문제 2: 차트 데이터가 안 보임
**원인:** 데이터 소스 접근 권한 없음

**해결:**
```
can read on Dataset
all datasource access on all_datasource_access
```
추가

### 문제 3: 필터가 작동 안 함
**원인:** 필터 API 접근 권한 없음

**해결:**
```
can read on DashboardFilterStateRestApi
can explore json on Superset
```
추가

---

## 📝 설정 완료 후 확인사항

1. [ ] 시크릿 모드에서 대시보드 접속 가능
2. [ ] 차트 데이터가 정상 표시
3. [ ] 필터 조작 가능
4. [ ] 편집 버튼이 보이지 않음
5. [ ] SQL Lab 메뉴가 보이지 않음
6. [ ] iframe에서 정상 작동

---

## 💡 추가 팁

### Tip 1: 권한 백업
설정 전 현재 권한을 스크린샷으로 저장

### Tip 2: 단계적 추가
한 번에 모든 권한을 추가하지 말고:
1. 기본 권한 (can read 시리즈)
2. 테스트
3. 필요시 추가 권한

### Tip 3: 정기 검토
월 1회 Public 역할 권한 검토

---

## 📚 관련 문서

- [Superset 공식 문서 - Security](https://superset.apache.org/docs/security)
- [역할 기반 접근 제어 (RBAC)](https://superset.apache.org/docs/security/#roles-and-permissions)
- [대시보드 접근 제어](https://superset.apache.org/docs/using-superset/creating-your-first-dashboard/#controlling-access)

---

## ✅ 최종 체크

모든 설정이 완료되면:
- [ ] Public 역할에 읽기 권한만 있음
- [ ] 쓰기/삭제 권한 없음
- [ ] SQL Lab 접근 불가
- [ ] 시크릿 모드 테스트 완료
- [ ] iframe 테스트 완료
- [ ] 프론트엔드 개발자에게 공유 완료

설정 완료! 🎉



