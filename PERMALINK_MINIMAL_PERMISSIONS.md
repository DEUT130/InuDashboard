# 🔗 Permalink + Standalone 최소 권한 설정

Permalink URL에서 standalone 모드를 사용하려면 특별한 권한이 필요합니다.

---

## ✅ 최소 권한 설정 (정확히 이것만!)

### DashboardViewer 역할 Permissions

**Settings > List Roles > DashboardViewer > Permissions**

검색창에서 하나씩 찾아 체크:

```
1. can read on Dashboard
2. can read on Chart
3. can read on Dataset
4. can dashboard on Superset
5. can slice on Superset
6. can get embedded on Dashboard
7. can dashboard permalink on Superset
8. can read on DashboardPermalinkRestApi
9. can read on DashboardFilterStateRestApi
10. all datasource access on all_datasource_access
```

**총 10개 권한**

---

## ❌ 제거해야 할 권한 (보안)

현재 체크되어 있지만 제거 권장:

```
✗ all database access on all_database_access
✗ can read on Database
✗ can get on OpenApi
```

---

## 🎯 각 권한의 역할

| 권한 | 왜 필요한가 |
|------|-----------|
| `can read on Dashboard` | 대시보드 메타데이터 읽기 |
| `can read on Chart` | 차트 정보 읽기 |
| `can read on Dataset` | 데이터셋 정보 읽기 |
| `can dashboard on Superset` | 대시보드 뷰 접근 |
| `can slice on Superset` | 차트 뷰 접근 |
| `can get embedded on Dashboard` | 임베딩 모드 활성화 |
| `can dashboard permalink on Superset` | **Permalink URL 접근** ⭐ |
| `can read on DashboardPermalinkRestApi` | **Permalink 데이터 조회** ⭐ |
| `can read on DashboardFilterStateRestApi` | **필터 상태 읽기** ⭐ |
| `all datasource access` | 데이터 쿼리 실행 |

---

## 🔗 Permalink URL 형식

### 기본 Permalink
```
https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/p/dbDZ2Qe29yQ/
```

### Standalone 모드 (GUI 숨김)
```
https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/p/dbDZ2Qe29yQ/?standalone=true
```

### 필터 숨김
```
https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/p/dbDZ2Qe29yQ/?standalone=true&show_filters=0
```

### 제목 숨김
```
https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/p/dbDZ2Qe29yQ/?standalone=true&hide_title=1
```

### 모두 조합
```
https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/p/dbDZ2Qe29yQ/?standalone=true&show_filters=0&hide_title=1
```

---

## 🎨 보이는 요소 제어

### Standalone 모드 효과

**`?standalone=true` 추가 시:**

✅ **숨겨지는 것:**
- 상단 메뉴바
- Superset 로고
- 사이드바
- 편집 버튼
- 설정 버튼

✅ **보이는 것:**
- 대시보드 차트
- 필터 (show_filters=0 추가하면 숨김)
- 대시보드 제목 (hide_title=1 추가하면 숨김)

---

## 📊 Permalink vs 일반 URL

### Permalink 장점

**Permalink (`/dashboard/p/xxx/`):**
- ✅ 짧고 깔끔한 URL
- ✅ 필터 상태 저장됨
- ✅ 공유하기 쉬움
- ✅ ID 노출 안 됨

**일반 URL (`/dashboard/1/`):**
- ✅ 직접적
- ✅ 추가 권한 불필요
- ❌ 대시보드 ID 노출
- ❌ 필터 상태 별도 파라미터

---

## 🔐 보안 비교

### 최소 권한 (10개) - 권장 ✅

```python
10개 필수 권한만
→ 읽기 전용
→ 다른 대시보드 접근 불가
→ 편집 불가
→ SQL Lab 불가
```

### 과도한 권한 (위험) ❌

```python
+ all database access
+ can explore on Superset
+ menu access on Dashboards
→ 모든 DB 접근 가능 ⚠️
→ 모든 차트 접근 가능 ⚠️
→ 대시보드 목록 보기 가능 ⚠️
```

---

## 🧪 테스트 체크리스트

권한 설정 후 시크릿 모드에서 확인:

### 1. Permalink 접근
```
URL: https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/p/dbDZ2Qe29yQ/
결과: ✓ 로그인 없이 대시보드 보임
```

### 2. Standalone 모드
```
URL: .../?standalone=true
결과: ✓ 메뉴바 숨겨짐, 차트만 보임
```

### 3. 필터 작동
```
필터 조작
결과: ✓ 차트 데이터 변경됨
```

### 4. 편집 불가
```
편집 시도
결과: ✓ 편집 버튼 없음
```

### 5. 다른 대시보드 접근
```
URL: /superset/dashboard/2/
결과: ✓ 로그인 화면 또는 권한 없음
```

---

## 🚨 문제 해결

### 문제 1: "standalone=true가 안 먹혀요"

**증상:**
```
?standalone=true 추가해도 메뉴바가 보임
```

**원인:** 권한 부족

**해결:**
```
✓ can dashboard on Superset
✓ can get embedded on Dashboard
```
두 권한이 있는지 확인

---

### 문제 2: "Permalink가 안 열려요"

**증상:**
```
/superset/dashboard/p/xxx/ 접근 시 404 또는 권한 오류
```

**원인:** Permalink 권한 없음

**해결:**
```
✓ can dashboard permalink on Superset
✓ can read on DashboardPermalinkRestApi
```
두 권한 추가

---

### 문제 3: "필터가 작동 안 해요"

**증상:**
```
필터 변경해도 차트가 안 바뀜
```

**원인:** 필터 API 권한 없음

**해결:**
```
✓ can read on DashboardFilterStateRestApi
```
권한 추가

---

### 문제 4: "차트 데이터가 안 보여요"

**증상:**
```
대시보드는 보이지만 차트가 비어있음
```

**원인:** 데이터 접근 권한 없음

**해결:**
```
✓ all datasource access on all_datasource_access
✓ can read on Dataset
```
두 권한 확인

---

## 💡 iframe 임베딩 예제

### HTML

```html
<!DOCTYPE html>
<html>
<head>
    <title>대시보드</title>
    <style>
        body { margin: 0; padding: 0; }
        iframe { border: none; }
    </style>
</head>
<body>
    <iframe 
        src="https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/p/dbDZ2Qe29yQ/?standalone=true"
        width="100%"
        height="100vh"
    ></iframe>
</body>
</html>
```

### React

```tsx
const Dashboard = () => {
  const permalinkId = "dbDZ2Qe29yQ";
  const baseUrl = "https://configure-nebraska-handed-rent.trycloudflare.com";
  const url = `${baseUrl}/superset/dashboard/p/${permalinkId}/?standalone=true`;
  
  return (
    <iframe
      src={url}
      width="100%"
      height="800px"
      frameBorder="0"
      title="Dashboard"
    />
  );
};
```

---

## 📝 설정 완료 체크리스트

모든 단계를 완료했는지 확인:

- [ ] DashboardViewer 역할에 10개 권한 추가
- [ ] 불필요한 권한 제거 (all database access 등)
- [ ] 대시보드 Access 탭에 DashboardViewer 추가
- [ ] superset_config.py에서 PUBLIC_ROLE_LIKE = "DashboardViewer"
- [ ] Docker 재시작
- [ ] Permalink + ?standalone=true URL 테스트
- [ ] 시크릿 모드에서 확인
- [ ] iframe 테스트 (필요시)

---

## 🎯 최종 URL 형식

**권장 URL (모든 GUI 요소 숨김):**

```
https://configure-nebraska-handed-rent.trycloudflare.com/superset/dashboard/p/dbDZ2Qe29yQ/?standalone=true&show_filters=0&hide_title=1
```

**효과:**
- ✅ 메뉴바 없음
- ✅ 로고 없음
- ✅ 제목 없음
- ✅ 필터 없음
- ✅ 차트만 보임

**필터 보이게 하려면:**
```
?standalone=true&hide_title=1
```

**제목도 보이게 하려면:**
```
?standalone=true
```

---

## ✅ 성공 확인

모든 설정 후 다음이 작동하면 성공:

1. ✅ Permalink URL 접근 가능 (로그인 없이)
2. ✅ `?standalone=true` 로 메뉴 숨김
3. ✅ 차트와 필터만 보임
4. ✅ 필터 조작 가능
5. ✅ 데이터 정상 표시
6. ✅ 편집 불가
7. ✅ 다른 대시보드 접근 불가

완료! 🎉



