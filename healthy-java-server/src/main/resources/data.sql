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

INSERT INTO vital_sign (user_id, systolic, diastolic, respiratory_rate, heart_rate, sample_time)
SELECT * FROM (
  SELECT 1, 126, 83, 16, 101, '2026-05-15 09:30:00'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM vital_sign WHERE user_id = 1 AND sample_time = '2026-05-15 09:30:00') LIMIT 1;
