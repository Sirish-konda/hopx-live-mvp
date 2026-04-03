CREATE DATABASE IF NOT EXISTS hopx_live_mvp;
USE hopx_live_mvp;
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  token VARCHAR(255) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE service_categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  icon VARCHAR(100) DEFAULT NULL
);
CREATE TABLE providers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  provider_type ENUM('individual', 'team', 'company') NOT NULL,
  category_id INT NOT NULL,
  subcategory VARCHAR(100),
  location VARCHAR(150) NOT NULL,
  capacity INT NOT NULL DEFAULT 1,
  availability_status ENUM('available', 'limited', 'unavailable') DEFAULT 'available',
  rating DECIMAL(2, 1) DEFAULT 4.5,
  FOREIGN KEY (category_id) REFERENCES service_categories(id)
);
CREATE TABLE service_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  category_id INT NOT NULL,
  subcategory VARCHAR(100),
  role_service_type VARCHAR(150) NOT NULL,
  quantity_needed INT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  shift_timing VARCHAR(100),
  duration VARCHAR(100),
  work_mode ENUM('on_site', 'off_site') NOT NULL,
  location VARCHAR(200) NOT NULL,
  budget_type ENUM('hourly', 'daily', 'fixed', 'quote_based') NOT NULL,
  budget_amount DECIMAL(10, 2) DEFAULT NULL,
  provider_preference ENUM('individual', 'team', 'company', 'any') DEFAULT 'any',
  tools_required TEXT,
  transport_requirement VARCHAR(150),
  notes TEXT,
  partial_fulfillment TINYINT(1) DEFAULT 0,
  order_model ENUM(
    'instant_booking',
    'request_for_quote',
    'quantity_booking'
  ) DEFAULT 'quantity_booking',
  status ENUM('open', 'in_progress', 'fulfilled', 'cancelled') DEFAULT 'open',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (category_id) REFERENCES service_categories(id)
);
CREATE TABLE request_matches (
  id INT AUTO_INCREMENT PRIMARY KEY,
  request_id INT NOT NULL,
  provider_id INT NOT NULL,
  match_score INT NOT NULL DEFAULT 0,
  matched_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (request_id) REFERENCES service_requests(id),
  FOREIGN KEY (provider_id) REFERENCES providers(id)
);