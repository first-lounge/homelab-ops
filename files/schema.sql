-- 중고차 크롤링(UsedCar) 스키마

-- 1. crawling: 크롤링 결과를 잠깐 담는 임시 테이블
CREATE TABLE IF NOT EXISTS crawling (
    id           INT,
    name         VARCHAR,
    price        INT,          -- 단위: 만원
    pc_type      VARCHAR,      -- 지불 방식
    model_year   VARCHAR(7),   -- 예: 2021-03
    km           INT,
    fuel         VARCHAR,
    area         VARCHAR,
    url          VARCHAR,
    crawled_at   DATE,
    monthly_cost INT           -- 월 지불 금액, 단위: 만원
);

-- 2. main: 차량 정보 (차량 1대 = 1줄)
CREATE TABLE IF NOT EXISTS main (
    id         INT PRIMARY KEY,
    name       VARCHAR,
    model_year VARCHAR(7),
    km         INT,
    fuel       VARCHAR,
    area       VARCHAR,
    url        VARCHAR
);

-- 3. sales_list: 판매 상태 (차량 1대 = 1줄)
CREATE TABLE IF NOT EXISTS sales_list (
    id         INT PRIMARY KEY REFERENCES main (id),
    is_sold    BOOLEAN NOT NULL DEFAULT FALSE,
    crawled_at DATE,
    sold_at    DATE
);

-- 4. price_info: 가격 정보 (차량 1대 = 지불 방식 수만큼 여러 줄)
CREATE TABLE IF NOT EXISTS price_info (
    id           INT NOT NULL REFERENCES main (id),
    pc_type      VARCHAR,      -- 2025년 데이터 일부는 NULL. UNIQUE는 NULL끼리 겹쳐도 허용
    monthly_cost INT,
    price        INT,
    CONSTRAINT price_info_id_pc_type_key UNIQUE (id, pc_type)
);

-- 이미 만들어진 테이블에도 적용 (이미 NULL 허용이면 아무 일도 안 일어남)
ALTER TABLE price_info ALTER COLUMN pc_type DROP NOT NULL;
