-- ============================================
-- 집계 테이블: T_ADMISSION_STATS
-- 목적: 전형별 신입생 통계 (빠른 조회)
-- ============================================
-- 
-- 실행 방법:
-- MySQL Workbench 또는 MySQL CLI에서 실행
--

USE inudb;  -- 데이터베이스명 확인 후 수정

-- ============================================
-- Step 1: 기존 테이블 삭제 (있다면)
-- ============================================
DROP TABLE IF EXISTS T_ADMISSION_STATS;

-- ============================================
-- Step 2: 집계 테이블 생성 + 데이터 입력
-- ============================================
CREATE TABLE T_ADMISSION_STATS AS
SELECT 
  ENTR_YY,
  HG_NM,
  EXAM_CLSF_GBN_NM,
  COUNT(PERS_NO) AS STUDENT_COUNT,
  MAX(PERS_NO) AS LAST_UPDATED  -- 마지막 업데이트 확인용
FROM V_STUDENT
WHERE ENTR_YY >= 2010
  AND HG_NM IS NOT NULL
  AND EXAM_CLSF_GBN_NM IS NOT NULL
GROUP BY ENTR_YY, HG_NM, EXAM_CLSF_GBN_NM;

-- ============================================
-- Step 3: 인덱스 추가 (빠른 조회)
-- ============================================
ALTER TABLE T_ADMISSION_STATS
ADD INDEX idx_year (ENTR_YY),
ADD INDEX idx_dept (HG_NM),
ADD INDEX idx_exam (EXAM_CLSF_GBN_NM),
ADD INDEX idx_year_dept (ENTR_YY, HG_NM);

-- ============================================
-- Step 4: 확인
-- ============================================
SELECT 
  COUNT(*) AS total_rows,
  MIN(ENTR_YY) AS min_year,
  MAX(ENTR_YY) AS max_year,
  COUNT(DISTINCT HG_NM) AS dept_count,
  COUNT(DISTINCT EXAM_CLSF_GBN_NM) AS exam_type_count
FROM T_ADMISSION_STATS;

-- 샘플 데이터 확인
SELECT * FROM T_ADMISSION_STATS
ORDER BY ENTR_YY DESC, STUDENT_COUNT DESC
LIMIT 20;

-- ============================================
-- 사용 방법:
-- ============================================
-- 
-- Superset에서 이 테이블을 Dataset으로 추가
-- Data → Datasets → + Dataset
-- Table: T_ADMISSION_STATS
--
-- Chart 생성:
-- X-Axis: ENTR_YY
-- Metrics: SUM(STUDENT_COUNT)
-- Series: EXAM_CLSF_GBN_NM
-- Filters: HG_NM = '국어교육학과'
--
-- ============================================
-- 데이터 업데이트 (필요할 때마다):
-- ============================================
-- 
-- 전체 재생성 (안전):
-- TRUNCATE TABLE T_ADMISSION_STATS;
-- INSERT INTO T_ADMISSION_STATS
-- SELECT ... (위의 SELECT 문);
--
-- 또는 특정 연도만 업데이트:
-- DELETE FROM T_ADMISSION_STATS WHERE ENTR_YY = 2025;
-- INSERT INTO T_ADMISSION_STATS
-- SELECT ... WHERE ENTR_YY = 2025;
--



