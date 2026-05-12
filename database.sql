-- TechStream Portal Database - High Level Schema
-- MySQL Schema & Seed Data
-- Version: 2.0 (Enhanced with Analytics, Comments, Notifications, Downloads)

CREATE DATABASE IF NOT EXISTS techstream_portal
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE techstream_portal;

-- =============================
-- CORE TABLES
-- =============================

-- Users table
CREATE TABLE IF NOT EXISTS users (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin', 'moderator', 'student') DEFAULT 'student',
  avatar_url VARCHAR(255) DEFAULT NULL,
  bio TEXT DEFAULT NULL,
  is_active BOOLEAN DEFAULT TRUE,
  last_login TIMESTAMP NULL DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_email (email),
  INDEX idx_username (username),
  INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Resources table (Enhanced)
CREATE TABLE IF NOT EXISTS resources (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(250) NOT NULL,
  description TEXT DEFAULT NULL,
  subject ENUM('et', 'sft', 'ict') NOT NULL,
  category ENUM('past', 'note', 'model', 'guide', 'tutorial') NOT NULL,
  year VARCHAR(10) NOT NULL DEFAULT '2024',
  pages INT UNSIGNED DEFAULT 0,
  file_size VARCHAR(20) DEFAULT '',
  resource_url TEXT DEFAULT '',
  image_url TEXT DEFAULT '',
  file_path VARCHAR(500) DEFAULT NULL,
  file_type ENUM('pdf', 'doc', 'docx', 'image', 'other') DEFAULT 'pdf',
  uploaded_by INT UNSIGNED DEFAULT NULL,
  download_count INT UNSIGNED DEFAULT 0,
  view_count INT UNSIGNED DEFAULT 0,
  is_featured BOOLEAN DEFAULT FALSE,
  is_published BOOLEAN DEFAULT TRUE,
  tags JSON DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_subject (subject),
  INDEX idx_category (category),
  INDEX idx_year (year),
  INDEX idx_uploaded_by (uploaded_by),
  INDEX idx_published (is_published),
  INDEX idx_featured (is_featured),
  FULLTEXT idx_search (title, description)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- User favorites table
CREATE TABLE IF NOT EXISTS user_favorites (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NOT NULL,
  resource_id INT UNSIGNED NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY unique_favorite (user_id, resource_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================
-- NEW ENHANCED TABLES
-- =============================

-- Download tracking table
CREATE TABLE IF NOT EXISTS resource_downloads (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED DEFAULT NULL,
  resource_id INT UNSIGNED NOT NULL,
  ip_address VARCHAR(45) DEFAULT '',
  user_agent VARCHAR(500) DEFAULT '',
  download_method ENUM('direct', 'drive', 'external') DEFAULT 'direct',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
  FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE,
  INDEX idx_resource (resource_id),
  INDEX idx_user (user_id),
  INDEX idx_date (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- View tracking table
CREATE TABLE IF NOT EXISTS resource_views (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED DEFAULT NULL,
  resource_id INT UNSIGNED NOT NULL,
  ip_address VARCHAR(45) DEFAULT '',
  viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
  FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE,
  INDEX idx_resource (resource_id),
  INDEX idx_user (user_id),
  INDEX idx_date (viewed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Comments table
CREATE TABLE IF NOT EXISTS comments (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NOT NULL,
  resource_id INT UNSIGNED NOT NULL,
  parent_id INT UNSIGNED DEFAULT NULL,
  content TEXT NOT NULL,
  is_approved BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE,
  FOREIGN KEY (parent_id) REFERENCES comments(id) ON DELETE CASCADE,
  INDEX idx_resource (resource_id),
  INDEX idx_user (user_id),
  INDEX idx_parent (parent_id),
  INDEX idx_approved (is_approved)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Notifications table
CREATE TABLE IF NOT EXISTS notifications (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NOT NULL,
  type ENUM('upload', 'download', 'comment', 'favorite', 'system', 'reminder') NOT NULL,
  title VARCHAR(200) NOT NULL,
  message TEXT NOT NULL,
  link VARCHAR(500) DEFAULT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  read_at TIMESTAMP NULL DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_user_unread (user_id, is_read),
  INDEX idx_type (type),
  INDEX idx_date (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Analytics table (Daily stats)
CREATE TABLE IF NOT EXISTS analytics_daily (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  date DATE NOT NULL UNIQUE,
  total_views INT UNSIGNED DEFAULT 0,
  total_downloads INT UNSIGNED DEFAULT 0,
  new_users INT UNSIGNED DEFAULT 0,
  new_resources INT UNSIGNED DEFAULT 0,
  new_comments INT UNSIGNED DEFAULT 0,
  new_favorites INT UNSIGNED DEFAULT 0,
  et_views INT UNSIGNED DEFAULT 0,
  sft_views INT UNSIGNED DEFAULT 0,
  ict_views INT UNSIGNED DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_date (date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tags table
CREATE TABLE IF NOT EXISTS tags (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE,
  slug VARCHAR(50) NOT NULL UNIQUE,
  usage_count INT UNSIGNED DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_slug (slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Resource tags pivot table
CREATE TABLE IF NOT EXISTS resource_tags (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  resource_id INT UNSIGNED NOT NULL,
  tag_id INT UNSIGNED NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY unique_resource_tag (resource_id, tag_id),
  FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE,
  FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE,
  INDEX idx_tag (tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- User activity log (Enhanced)
CREATE TABLE IF NOT EXISTS activity_log (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED DEFAULT NULL,
  action VARCHAR(50) NOT NULL,
  resource_id INT UNSIGNED DEFAULT NULL,
  details JSON DEFAULT NULL,
  ip_address VARCHAR(45) DEFAULT '',
  user_agent VARCHAR(500) DEFAULT '',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_user_action (user_id, action),
  INDEX idx_date (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Sessions table (For persistent login)
CREATE TABLE IF NOT EXISTS sessions (
  id VARCHAR(128) PRIMARY KEY,
  user_id INT UNSIGNED NOT NULL,
  ip_address VARCHAR(45) DEFAULT '',
  user_agent VARCHAR(500) DEFAULT '',
  last_active TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  expires_at TIMESTAMP NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_user (user_id),
  INDEX idx_expires (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================
-- SEED DATA
-- =============================

-- Default users (password: Admin@123 for admin, Student@123 for student)
INSERT INTO users (username, email, password_hash, role) VALUES
('admin', 'admin@techstream.lk', '$2y$10$E7XKzV8ZqY5gQ7jK6xLbO.Vj5n5qZ6qG9qK3zN6wP1mL7rS8tU0aW', 'admin'),
('student', 'student@techstream.lk', '$2y$10$E7XKzV8ZqY5gQ7jK6xLbO.Vj5n5qZ6qG9qK3zN6wP1mL7rS8tU0aW', 'student');

-- Seed resources
INSERT INTO resources (title, description, subject, category, year, pages, file_size, image_url, uploaded_by) VALUES
('2024 A/L E.T. Past Paper', 'Complete past paper for 2024 Advanced Level Electronics Technology examination with all sections.', 'et', 'past', '2024', 32, '2.1 MB', 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=400&h=300&fit=crop', 1),
('2023 A/L E.T. Past Paper', 'Previous year paper for Electronics Technology A/L examination.', 'et', 'past', '2023', 30, '1.9 MB', 'https://images.unsplash.com/photo-1581092162384-8987c1d64718?w=400&h=300&fit=crop', 1),
('2022 A/L E.T. Past Paper', '2022 Electronics Technology past paper with marking scheme.', 'et', 'past', '2022', 28, '1.7 MB', 'https://images.unsplash.com/photo-1555664424-778a1e5e1b48?w=400&h=300&fit=crop', 1),
('E.T. Short Notes - Circuit Analysis', 'Comprehensive notes covering circuit analysis, Ohm''s law, Kirchhoff''s laws, and network theorems.', 'et', 'note', '2024', 18, '0.8 MB', 'https://images.unsplash.com/photo-1608248597279-f99d160bfcbc?w=400&h=300&fit=crop', 1),
('E.T. Short Notes - Digital Logic', 'Digital electronics notes covering logic gates, flip-flops, counters, and registers.', 'et', 'note', '2023', 14, '0.6 MB', 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400&h=300&fit=crop', 1),
('E.T. Model Answers 2023', 'Model answers and marking scheme for 2023 E.T. past paper.', 'et', 'model', '2023', 20, '1.2 MB', 'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=400&h=300&fit=crop', 1),
('2024 A/L S.F.T. Past Paper', 'Science for Technology past paper 2024 - All sections included.', 'sft', 'past', '2024', 36, '2.4 MB', 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=400&h=300&fit=crop', 1),
('2023 A/L S.F.T. Past Paper', '2023 S.F.T. examination past paper with diagrams.', 'sft', 'past', '2023', 34, '2.2 MB', 'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=400&h=300&fit=crop', 1),
('2022 A/L S.F.T. Past Paper', 'Science for Technology 2022 past paper.', 'sft', 'past', '2022', 32, '2.0 MB', 'https://images.unsplash.com/photo-1507413245164-6160d8298b31?w=400&h=300&fit=crop', 1),
('S.F.T. Short Notes - Mechanics', 'Complete mechanics notes covering forces, motion, energy, and momentum.', 'sft', 'note', '2024', 22, '1.0 MB', 'https://images.unsplash.com/photo-1581092795360-fd1ca04f0952?w=400&h=300&fit=crop', 1),
('S.F.T. Short Notes - Electricity', 'Electricity and magnetism notes for S.F.T. students.', 'sft', 'note', '2024', 16, '0.7 MB', 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=400&h=300&fit=crop', 1),
('S.F.T. Model Answers 2024', 'Model answers for 2024 S.F.T. past paper with detailed explanations.', 'sft', 'model', '2024', 28, '1.6 MB', 'https://images.unsplash.com/photo-1581092335397-9583eb92d236?w=400&h=300&fit=crop', 1),
('2024 A/L I.C.T. Past Paper', 'Information and Communication Technology 2024 past paper.', 'ict', 'past', '2024', 40, '2.8 MB', 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=400&h=300&fit=crop', 1),
('2023 A/L I.C.T. Past Paper', '2023 I.C.T. past paper with programming section.', 'ict', 'past', '2023', 38, '2.5 MB', 'https://images.unsplash.com/photo-1550751827-4bd374c3f58b?w=400&h=300&fit=crop', 1),
('2022 A/L I.C.T. Past Paper', 'Information Technology past paper 2022.', 'ict', 'past', '2022', 36, '2.3 MB', 'https://images.unsplash.com/photo-1563206767-5b18f218e8de?w=400&h=300&fit=crop', 1),
('I.C.T. Short Notes - Networking', 'Computer networking notes covering OSI model, TCP/IP, protocols, and network security.', 'ict', 'note', '2024', 24, '1.1 MB', 'https://images.unsplash.com/photo-1544197150-b99a580bb7a8?w=400&h=300&fit=crop', 1),
('I.C.T. Short Notes - Databases', 'Database management notes covering SQL, normalization, ER diagrams, and transactions.', 'ict', 'note', '2023', 20, '0.9 MB', 'https://images.unsplash.com/photo-1544383835-bda2bc66a55d?w=400&h=300&fit=crop', 1),
('I.C.T. Model Answers 2024', 'Model answers for 2024 I.C.T. past paper with code examples.', 'ict', 'model', '2024', 30, '1.8 MB', 'https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=400&h=300&fit=crop', 1);

-- Seed tags
INSERT INTO tags (name, slug) VALUES
('Past Paper', 'past-paper'),
('Short Notes', 'short-notes'),
('Model Answers', 'model-answers'),
('Electronics', 'electronics'),
('Science', 'science'),
('ICT', 'ict'),
('A/L 2024', 'al-2024'),
('A/L 2023', 'al-2023'),
('Circuits', 'circuits'),
('Programming', 'programming'),
('Networking', 'networking'),
('Databases', 'databases');

-- Seed analytics data (last 7 days)
INSERT INTO analytics_daily (date, total_views, total_downloads, new_users, new_resources, new_comments, new_favorites, et_views, sft_views, ict_views) VALUES
(CURDATE() - INTERVAL 6 DAY, 45, 12, 2, 0, 3, 5, 15, 18, 12),
(CURDATE() - INTERVAL 5 DAY, 52, 18, 1, 2, 5, 8, 18, 20, 14),
(CURDATE() - INTERVAL 4 DAY, 38, 15, 0, 1, 2, 4, 12, 14, 12),
(CURDATE() - INTERVAL 3 DAY, 67, 25, 3, 3, 8, 12, 22, 25, 20),
(CURDATE() - INTERVAL 2 DAY, 58, 22, 1, 1, 6, 9, 19, 21, 18),
(CURDATE() - INTERVAL 1 DAY, 71, 30, 2, 2, 10, 15, 24, 26, 21),
(CURDATE(), 85, 35, 4, 4, 12, 18, 28, 30, 27);

-- =============================
-- GRANT PERMISSIONS
-- =============================
-- Change 'your_password' to your actual MySQL password
-- CREATE USER IF NOT EXISTS 'techstream_user'@'localhost' IDENTIFIED BY 'your_password';
-- GRANT ALL PRIVILEGES ON techstream_portal.* TO 'techstream_user'@'localhost';
-- FLUSH PRIVILEGES;
