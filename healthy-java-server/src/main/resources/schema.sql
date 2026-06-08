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
