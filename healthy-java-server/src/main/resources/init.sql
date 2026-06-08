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

CREATE TABLE IF NOT EXISTS user_device (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  device_name VARCHAR(100),
  device_brand VARCHAR(100),
  device_price VARCHAR(32),
  device_image VARCHAR(255),
  purchase_time VARCHAR(64),
  order_no VARCHAR(64),
  pay_status INT DEFAULT 0,
  pay_method VARCHAR(32),
  pay_token VARCHAR(64)
);

CREATE TABLE IF NOT EXISTS sleep (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  duration_minutes INT NOT NULL,
  record_time VARCHAR(64)
);

CREATE TABLE IF NOT EXISTS diet_advice (
  id INT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(255),
  content TEXT,
  tag VARCHAR(32),
  color VARCHAR(16),
  emoji VARCHAR(16)
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS diet_favorite (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  advice_id INT NOT NULL,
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

INSERT INTO healthy_news (title, content, image_source, reporter, create_time)
SELECT * FROM (
  SELECT '婴幼儿夏季吹空调指南：避免直吹与温差过大',
         '炎热夏季空调成为家庭必备，但婴幼儿身体调节能力较弱，使用空调需格外注意。建议室温保持在 26℃ 左右，与室外温差不超过 7℃；切勿让冷风直接对着宝宝吹，可调整出风方向朝上或加装挡风板；定期清洗空调滤网避免滋生细菌；空调房内可放置一盆清水或使用加湿器，防止空气过于干燥导致宝宝喉咙不适；进出空调房前给宝宝适当增减衣物，避免温差刺激引发感冒。',
         'rawfile/news/e5b99b2acd05d5e17206094155ce814c.jpg',
         '陈静怡',
         '2024-08-05 14:20:00'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM healthy_news WHERE title = '婴幼儿夏季吹空调指南：避免直吹与温差过大') LIMIT 1;

INSERT INTO healthy_news (title, content, image_source, reporter, create_time)
SELECT * FROM (
  SELECT '新学期"心"开始：开学心理调适指南',
         '新学期伊始，学生从假期的放松状态切换到紧张的学习节奏，容易出现焦虑、失眠、注意力不集中等"开学综合症"。家长和老师应给予理解与支持，帮助孩子逐步调整作息，提前一周恢复早睡早起；与孩子一起制定切合实际的学习计划，避免一开学就高强度学习；多倾听少说教，关注孩子的情绪变化；鼓励孩子参与体育锻炼和社交活动，释放压力。若情绪低落持续超过两周或伴随明显身体不适，应及时寻求专业心理咨询。',
         'rawfile/news/2e2ab4c71f41fe07d7f25d67a6a8c71f.jpg',
         '林若曦',
         '2024-09-01 08:30:00'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM healthy_news WHERE title = '新学期"心"开始：开学心理调适指南') LIMIT 1;

INSERT INTO healthy_news (title, content, image_source, reporter, create_time)
SELECT * FROM (
  SELECT '心血管病防治：中国每5例死亡中就有2例死于心血管病',
         '心血管疾病已成为我国居民健康的头号威胁，每 5 例死亡中就有 2 例与心血管病相关。影响心血管健康的主要因素包括：饮食结构（高盐高脂）、缺乏运动、吸烟酗酒、超重肥胖、心理压力过大等。预防建议：1）饮食上控制盐分摄入（每日不超过 5 克），多吃蔬菜水果与全谷物；2）每周至少进行 150 分钟中等强度有氧运动；3）戒烟限酒；4）保持体重指数（BMI）在 18.5–23.9 之间；5）学会管理压力，保证 7–8 小时睡眠；6）40 岁以上人群每年体检一次，监测血压、血脂、血糖。早预防早干预，是降低心血管病风险的关键。',
         'rawfile/news/f045a89e612a12be9a9506c5e631a5fb.jpg',
         '赵建国',
         '2024-09-29 09:00:00'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM healthy_news WHERE title = '心血管病防治：中国每5例死亡中就有2例死于心血管病') LIMIT 1;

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

INSERT INTO diet_advice (title, content, tag, color, emoji)
SELECT * FROM (
  SELECT '低盐低脂', '每日食盐摄入量不超过5克，烹饪时少油炸，多蒸煮。', '核心', '#4CAF50', '🧂'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM diet_advice WHERE title = '低盐低脂') LIMIT 1;

INSERT INTO diet_advice (title, content, tag, color, emoji)
SELECT * FROM (
  SELECT '规律三餐', '早餐要吃好，午餐要吃饱，晚餐要吃少。睡前3小时尽量不进食。', '习惯', '#2196F3', '🍱'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM diet_advice WHERE title = '规律三餐') LIMIT 1;

INSERT INTO diet_advice (title, content, tag, color, emoji)
SELECT * FROM (
  SELECT '控糖限酒', '减少含糖饮料摄入，过量饮酒会增加肝脏负担，建议戒烟限酒。', '警告', '#FF5722', '🍷'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM diet_advice WHERE title = '控糖限酒') LIMIT 1;

INSERT INTO diet_advice (title, content, tag, color, emoji)
SELECT * FROM (
  SELECT '优质蛋白', '多摄入鱼、虾、蛋、奶及豆制品，补充身体所需氨基酸。', '营养', '#9C27B0', '🥚'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM diet_advice WHERE title = '优质蛋白') LIMIT 1;

INSERT INTO diet_advice (title, content, tag, color, emoji)
SELECT * FROM (
  SELECT '果蔬充足', '每天保证"一斤菜，半斤果"，深色蔬菜应占一半以上。', '推荐', '#8BC34A', '🥦'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM diet_advice WHERE title = '果蔬充足') LIMIT 1;

INSERT INTO diet_advice (title, content, tag, color, emoji)
SELECT * FROM (
  SELECT '足量饮水', '成年人每日饮水量建议1500-1700毫升，少量多次，白开水最佳。', '习惯', '#03A9F4', '💧'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM diet_advice WHERE title = '足量饮水') LIMIT 1;
