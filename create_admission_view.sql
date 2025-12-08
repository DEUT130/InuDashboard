-- ============================================
-- V_STUDENT_ADMISSION_COMPLETE
-- 전형별 신입생 통계 View (N/A 없음)
-- ============================================
-- 
-- 실행 방법:
-- 1. MySQL Workbench/CLI에서 실행
-- 2. 또는 Docker MySQL 컨테이너에서 실행:
--    docker-compose exec [mysql-container] mysql -u [user] -p [database] < create_admission_view.sql
--

USE inudb;  -- 또는 해당 데이터베이스명

DROP VIEW IF EXISTS V_STUDENT_ADMISSION_COMPLETE;

CREATE VIEW V_STUDENT_ADMISSION_COMPLETE AS
WITH 
-- 1. 연도 범위
all_years AS (
  SELECT 2016 AS ENTR_YY UNION ALL SELECT 2017 UNION ALL
  SELECT 2018 UNION ALL SELECT 2019 UNION ALL
  SELECT 2020 UNION ALL SELECT 2021 UNION ALL
  SELECT 2022 UNION ALL SELECT 2023 UNION ALL
  SELECT 2024 UNION ALL SELECT 2025
),
-- 2. 전형 목록
all_admissions AS (
  SELECT DISTINCT SELECT_GBN
  FROM V_STUDENT
  WHERE SELECT_GBN IS NOT NULL
    AND SELECT_GBN != ''
    AND ENTR_YY >= 2016
),
-- 3. 모든 조합
all_combinations AS (
  SELECT 
    y.ENTR_YY,
    a.SELECT_GBN
  FROM all_years y
  CROSS JOIN all_admissions a
)

-- 4. 실제 데이터와 조인
SELECT 
  c.ENTR_YY,
  c.SELECT_GBN,
  COALESCE(COUNT(v.PERS_NO), 0) AS STUDENT_COUNT,
  -- 필터링을 위한 추가 컬럼
  MAX(v.COLG_NM) AS COLG_NM,
  MAX(v.HG_NM) AS HG_NM,
  MAX(v.MJ_NM) AS MJ_NM,
  MAX(v.ENTR_TM) AS ENTR_TM
FROM all_combinations c
LEFT JOIN V_STUDENT v 
  ON c.ENTR_YY = v.ENTR_YY 
  AND c.SELECT_GBN = v.SELECT_GBN
GROUP BY 
  c.ENTR_YY,
  c.SELECT_GBN;

-- 확인
SELECT * FROM V_STUDENT_ADMISSION_COMPLETE LIMIT 10;



