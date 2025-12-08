-- ============================================
-- MySQL View: 모든 연도-학과 조합을 자동으로 생성
-- ============================================
-- 
-- 이 View를 한 번만 생성하면, 모든 차트에서 N/A 없이 사용 가능!
-- Superset에 부하 없음 - MySQL이 처리
--

-- 1. View 삭제 (이미 있다면)
DROP VIEW IF EXISTS V_STUDENT_COMPLETE;

-- 2. View 생성
CREATE VIEW V_STUDENT_COMPLETE AS
SELECT 
  y.ENTR_YY,
  d.DEPT_NM,
  COALESCE(COUNT(v.PERS_NO), 0) AS STUDENT_COUNT,
  -- 추가 필요한 컬럼들 (있다면):
  d.COLLEGE_NM,
  d.DEPT_CODE
FROM (
  -- 모든 연도 생성 (2016~2030)
  SELECT 2016 AS ENTR_YY UNION ALL SELECT 2017 UNION ALL
  SELECT 2018 UNION ALL SELECT 2019 UNION ALL
  SELECT 2020 UNION ALL SELECT 2021 UNION ALL
  SELECT 2022 UNION ALL SELECT 2023 UNION ALL
  SELECT 2024 UNION ALL SELECT 2025 UNION ALL
  SELECT 2026 UNION ALL SELECT 2027 UNION ALL
  SELECT 2028 UNION ALL SELECT 2029 UNION ALL
  SELECT 2030
) y
CROSS JOIN (
  -- 모든 학과 가져오기 (자동)
  SELECT DISTINCT 
    DEPT_NM,
    COLLEGE_NM,  -- 만약 이 컬럼이 있다면
    DEPT_CODE    -- 만약 이 컬럼이 있다면
  FROM V_STUDENT
  WHERE DEPT_NM IS NOT NULL
) d
LEFT JOIN V_STUDENT v 
  ON y.ENTR_YY = v.ENTR_YY 
  AND d.DEPT_NM = v.DEPT_NM
GROUP BY y.ENTR_YY, d.DEPT_NM, d.COLLEGE_NM, d.DEPT_CODE
ORDER BY y.ENTR_YY, d.DEPT_NM;

-- ============================================
-- 사용 방법:
-- ============================================
-- 
-- Superset의 모든 차트에서 V_STUDENT 대신 V_STUDENT_COMPLETE 사용
-- 
-- 기존: SELECT ENTR_YY, COUNT(*) FROM V_STUDENT ...
-- 변경: SELECT ENTR_YY, STUDENT_COUNT FROM V_STUDENT_COMPLETE ...
--
-- ✅ N/A 자동으로 0으로 표시
-- ✅ Superset 부하 없음
-- ✅ 모든 필터링/크로스필터링 정상 작동
-- ✅ 한 번만 만들면 끝!
--



