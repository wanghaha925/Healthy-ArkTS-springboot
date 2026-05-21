INSERT INTO user (username, password, phone, create_time)
SELECT * FROM (
  SELECT 'zhangsan', '123456', '13800001111', '2024-11-12'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM user WHERE phone = '13800001111') LIMIT 1;

INSERT INTO healthy_news (title, content, image_source, reporter, create_time)
SELECT * FROM (
  SELECT '夏季防暑指南：科学应对高温天气',
         '每日注意补水、避免高温时段长时间户外活动，并适当补充电解质。',
         'rawfile/news/summer_heat.jpg',
         '王雪梅',
         '2024-07-15 09:30:00'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM healthy_news WHERE title = '夏季防暑指南：科学应对高温天气') LIMIT 1;

INSERT INTO healthy_news (title, content, image_source, reporter, create_time)
SELECT * FROM (
  SELECT '食品安全进校园：校园餐厅文化',
         '食品安全（food safety）指食品无毒、无害，符合应当有的营养要求，对人体健康不造成任何急性、亚急性或者慢性危害。根据倡导的食品安全定义，食品安全是"食物中有毒、有害物质对人体健康影响的公共卫生问题"。食品安全也是一门专门探讨在食品加工、存储、销售等过程中确保食品卫生及食用安全，降低疾病隐患，防范食物中毒的一个跨学科领域。',
         'rawfile/news/food_safety.jpg',
         '李明华',
         '2024-07-16 10:00:00'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM healthy_news WHERE title = '食品安全进校园：校园餐厅文化') LIMIT 1;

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
