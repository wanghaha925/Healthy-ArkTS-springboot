CREATE DATABASE IF NOT EXISTS healthy_app;
USE healthy_app;

CREATE TABLE IF NOT EXISTS user (
  id INT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(100) NOT NULL,
  password VARCHAR(255) NOT NULL,
  phone VARCHAR(20) NOT NULL UNIQUE,
  create_time VARCHAR(64)
);

CREATE TABLE IF NOT EXISTS healthy_news (
  id INT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(255),
  content TEXT,
  image_source TEXT,
  reporter VARCHAR(100),
  create_time VARCHAR(64)
);

CREATE TABLE IF NOT EXISTS healthy (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT,
  heart_rate VARCHAR(32),
  max_rate VARCHAR(32),
  state_rate VARCHAR(32),
  lactic_acid_valve_heart_rate VARCHAR(32),
  sleep_time VARCHAR(64),
  blood_pressure VARCHAR(32),
  create_time VARCHAR(64)
);

CREATE TABLE IF NOT EXISTS sport (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT,
  calorie VARCHAR(32),
  average_heartbeat VARCHAR(32),
  create_time VARCHAR(64)
);

CREATE TABLE IF NOT EXISTS vital_sign (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  systolic INT,
  diastolic INT,
  respiratory_rate INT,
  heart_rate INT,
  sample_time VARCHAR(64)
);

CREATE TABLE IF NOT EXISTS ai_chat_session (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  title VARCHAR(255),
  create_time VARCHAR(64),
  update_time VARCHAR(64)
);

CREATE TABLE IF NOT EXISTS ai_chat_message (
  id INT PRIMARY KEY AUTO_INCREMENT,
  session_id INT NOT NULL,
  role VARCHAR(32) NOT NULL,
  content TEXT,
  citations_json TEXT,
  create_time VARCHAR(64)
);

INSERT INTO user (username, password, phone, create_time)
SELECT * FROM (
  SELECT 'zhangsan', '123456', '13800001111', '2024-11-12'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM user WHERE phone = '13800001111') LIMIT 1;

INSERT INTO healthy_news (title, content, image_source, reporter, create_time)
SELECT * FROM (
  SELECT '夏季防暑指南：科学应对高温天气',
         '每日注意补水、避免高温时段长时间户外活动，并适当补充电解质。',
         'https://bpic.588ku.com/templet_pic/21/06/22/80847cff2f03c1ef6915afcab6633ad2.jpg!/fw/750/quality/90/unsharp/true/compress/true',
         '王雪梅',
         '2024-07-15 09:30:00'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM healthy_news WHERE title = '夏季防暑指南：科学应对高温天气') LIMIT 1;

INSERT INTO healthy (user_id, heart_rate, max_rate, state_rate, lactic_acid_valve_heart_rate, sleep_time, blood_pressure, create_time)
SELECT * FROM (
  SELECT 1, '100', '193', '70', '150', '8小时11分9秒', '140/100', '2024-07-15 09:30:00'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM healthy WHERE user_id = 1) LIMIT 1;

INSERT INTO sport (user_id, calorie, average_heartbeat, create_time)
SELECT * FROM (
  SELECT 1, '230', '102', '星期一'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM sport WHERE user_id = 1 AND create_time = '星期一') LIMIT 1;

INSERT INTO sport (user_id, calorie, average_heartbeat, create_time)
SELECT * FROM (
  SELECT 1, '320', '103', '星期二'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM sport WHERE user_id = 1 AND create_time = '星期二') LIMIT 1;

INSERT INTO sport (user_id, calorie, average_heartbeat, create_time)
SELECT * FROM (
  SELECT 1, '189', '106', '星期三'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM sport WHERE user_id = 1 AND create_time = '星期三') LIMIT 1;

INSERT INTO sport (user_id, calorie, average_heartbeat, create_time)
SELECT * FROM (
  SELECT 1, '170', '120', '星期四'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM sport WHERE user_id = 1 AND create_time = '星期四') LIMIT 1;

INSERT INTO sport (user_id, calorie, average_heartbeat, create_time)
SELECT * FROM (
  SELECT 1, '230', '117', '星期五'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM sport WHERE user_id = 1 AND create_time = '星期五') LIMIT 1;

INSERT INTO sport (user_id, calorie, average_heartbeat, create_time)
SELECT * FROM (
  SELECT 1, '245', '120', '星期六'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM sport WHERE user_id = 1 AND create_time = '星期六') LIMIT 1;

INSERT INTO sport (user_id, calorie, average_heartbeat, create_time)
SELECT * FROM (
  SELECT 1, '123', '109', '星期天'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM sport WHERE user_id = 1 AND create_time = '星期天') LIMIT 1;

INSERT INTO vital_sign (user_id, systolic, diastolic, respiratory_rate, heart_rate, sample_time)
SELECT * FROM (
  SELECT 1, 126, 83, 16, 101, '2026-05-15 09:30:00'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM vital_sign WHERE user_id = 1 AND sample_time = '2026-05-15 09:30:00') LIMIT 1;

INSERT INTO vital_sign (user_id, systolic, diastolic, respiratory_rate, heart_rate, sample_time)
SELECT * FROM (
  SELECT 1, 132, 86, 20, 116, '2026-05-15 09:30:05'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM vital_sign WHERE user_id = 1 AND sample_time = '2026-05-15 09:30:05') LIMIT 1;

INSERT INTO vital_sign (user_id, systolic, diastolic, respiratory_rate, heart_rate, sample_time)
SELECT * FROM (
  SELECT 1, 119, 79, 14, 90, '2026-05-15 09:30:10'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM vital_sign WHERE user_id = 1 AND sample_time = '2026-05-15 09:30:10') LIMIT 1;
