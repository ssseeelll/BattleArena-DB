-- ==========================================
-- 1. 데이터베이스 생성 및 선택
-- ==========================================
DROP DATABASE IF EXISTS battle_arena;
CREATE DATABASE battle_arena DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE battle_arena;

-- ==========================================
-- 2. 부모 테이블 생성 (players, matches, item_types)
-- ==========================================
CREATE TABLE players (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nickname VARCHAR(20) NOT NULL UNIQUE,
    best_score INT NOT NULL DEFAULT 0,
    total_score BIGINT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE matches (
    id INT AUTO_INCREMENT PRIMARY KEY,
    started_at DATETIME NOT NULL,
    ended_at DATETIME NOT NULL
);

CREATE TABLE item_types (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(30) NOT NULL,
    score INT NOT NULL DEFAULT 1
);

-- ==========================================
-- 3. 자식 테이블 생성 (match_results, item_pickups)
-- ==========================================
CREATE TABLE match_results (
    match_id INT NOT NULL,
    player_id INT NOT NULL,
    score INT NOT NULL DEFAULT 0 CHECK (score >= 0),
    ranking INT NOT NULL CHECK (ranking >= 1),
    PRIMARY KEY (match_id, player_id),
    FOREIGN KEY (match_id) REFERENCES matches(id),
    FOREIGN KEY (player_id) REFERENCES players(id)
);

CREATE TABLE item_pickups (
    id INT AUTO_INCREMENT PRIMARY KEY,
    match_id INT NOT NULL,
    player_id INT NOT NULL,
    item_type_id INT NOT NULL,
    picked_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (match_id) REFERENCES matches(id),
    FOREIGN KEY (player_id) REFERENCES players(id),
    FOREIGN KEY (item_type_id) REFERENCES item_types(id)
);

-- ==========================================
-- 4. 샘플 데이터 삽입 (각 테이블 5줄 이상)
-- ==========================================
INSERT INTO players (nickname, best_score, total_score) VALUES
('홍길동', 15, 120),
('김철수', 12, 85),
('이영희', 25, 210),
('박민수', 8, 40),
('최지우', 18, 150);

INSERT INTO matches (started_at, ended_at) VALUES
('2026-11-06 14:00:00', '2026-11-06 14:01:00'),
('2026-11-06 14:05:00', '2026-11-06 14:06:00'),
('2026-11-06 14:10:00', '2026-11-06 14:11:00'),
('2026-11-06 14:15:00', '2026-11-06 14:16:00'),
('2026-11-06 14:20:00', '2026-11-06 14:21:00');

INSERT INTO item_types (code, name, score) VALUES
('COIN', '황금 코인', 1),
('GEM', '파란 보석', 5),
('RUBY', '붉은 루비', 10),
('STAR', '무지개 별', 15),
('CROWN', '승리의 왕관', 20);

INSERT INTO match_results (match_id, player_id, score, ranking) VALUES
(1, 1, 15, 1),
(1, 2, 10, 2),
(2, 3, 25, 1),
(2, 1, 12, 2),
(3, 5, 18, 1),
(3, 4, 8, 2);

INSERT INTO item_pickups (match_id, player_id, item_type_id) VALUES
(1, 1, 2),
(1, 1, 3),
(1, 2, 2),
(2, 3, 4),
(2, 3, 3),
(3, 5, 5);

-- ==========================================
-- 5. 핵심 질문 5가지 조회 쿼리
-- ==========================================
-- Q1. 전체 누적 점수 TOP 10 조회
SELECT nickname, total_score, best_score
FROM players
ORDER BY total_score DESC
LIMIT 10;

-- Q2. 특정 플레이어(id = 1)의 최근 10판 전적 조회
SELECT m.id AS match_id, m.started_at, mr.score, mr.ranking
FROM match_results mr
JOIN matches m ON mr.match_id = m.id
WHERE mr.player_id = 1
ORDER BY m.started_at DESC
LIMIT 10;

-- Q3. 특정 매치(match_id = 1)의 플레이어별 순위 조회
SELECT mr.ranking, p.nickname, mr.score
FROM match_results mr
JOIN players p ON mr.player_id = p.id
WHERE mr.match_id = 1
ORDER BY mr.ranking ASC;

-- Q4. 특정 플레이어(player_id = 1)가 획득한 아이템 종류별 누적 횟수
SELECT it.name AS item_name, COUNT(*) AS pickup_count, SUM(it.score) AS earned_score
FROM item_pickups ip
JOIN item_types it ON ip.item_type_id = it.id
WHERE ip.player_id = 1
GROUP BY it.id, it.name;

-- Q5. 최고 기록(best_score)이 10점 이상인 플레이어 조회
SELECT id, nickname, best_score
FROM players
WHERE best_score >= 10
ORDER BY best_score DESC;
