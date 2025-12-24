-- db/schema.sql
CREATE DATABASE IF NOT EXISTS `food_ordering` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `food_ordering`;

CREATE TABLE `user` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `username` VARCHAR(32) NOT NULL UNIQUE,
  `password` VARCHAR(128) NOT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `role` ENUM('customer','admin') DEFAULT 'customer',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `dish` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `price` DECIMAL(10,2) NOT NULL,
  `image` VARCHAR(255) DEFAULT NULL,
  `description` TEXT DEFAULT NULL,
  `status` TINYINT DEFAULT 1,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `orders` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `user_id` INT NOT NULL,
  `total_price` DECIMAL(10,2) NOT NULL,
  `status` ENUM('pending','paid','finished','cancelled') DEFAULT 'pending',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `order_detail` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `order_id` INT NOT NULL,
  `dish_id` INT NOT NULL,
  `quantity` INT NOT NULL,
  `price` DECIMAL(10,2) NOT NULL,
  `taste` VARCHAR(128) DEFAULT NULL,
  `remark` VARCHAR(255) DEFAULT NULL,
  FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`dish_id`) REFERENCES `dish`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 可选扩展表：address、reviews

-- 分类表
CREATE TABLE `category` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(64) NOT NULL,
  `sort_order` INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 地址表
CREATE TABLE `address` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `user_id` INT NOT NULL,
  `consignee` VARCHAR(64) DEFAULT NULL,
  `phone` VARCHAR(32) DEFAULT NULL,
  `detail` VARCHAR(255) DEFAULT NULL,
  `is_default` TINYINT DEFAULT 0,
  FOREIGN KEY (`user_id`) REFERENCES `user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 评价表
CREATE TABLE `review` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `order_id` INT NOT NULL,
  `user_id` INT NOT NULL,
  `dish_id` INT NOT NULL,
  `score` TINYINT NOT NULL,
  `content` TEXT DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`),
  FOREIGN KEY (`user_id`) REFERENCES `user`(`id`),
  FOREIGN KEY (`dish_id`) REFERENCES `dish`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 操作日志
CREATE TABLE `log` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `user_id` INT DEFAULT NULL,
  `action` VARCHAR(64) NOT NULL,
  `target_type` VARCHAR(64) DEFAULT NULL,
  `target_id` INT DEFAULT NULL,
  `detail` TEXT DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 优惠券与活动（简化）
CREATE TABLE `coupon` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `code` VARCHAR(64) NOT NULL UNIQUE,
  `discount` DECIMAL(10,2) NOT NULL,
  `min_amount` DECIMAL(10,2) DEFAULT 0,
  `start_time` DATETIME DEFAULT NULL,
  `end_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `promotion` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(128) NOT NULL,
  `type` VARCHAR(32) DEFAULT 'discount',
  `config` TEXT DEFAULT NULL,
  `start_time` DATETIME DEFAULT NULL,
  `end_time` DATETIME DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 扩展字段：user, dish, orders
ALTER TABLE `user` 
  ADD COLUMN `email` VARCHAR(128) DEFAULT NULL,
  ADD COLUMN `avatar` VARCHAR(255) DEFAULT NULL,
  ADD COLUMN `status` ENUM('active','locked') DEFAULT 'active',
  ADD COLUMN `last_login_time` DATETIME DEFAULT NULL,
  ADD COLUMN `role` ENUM('customer','admin','merchant','courier') DEFAULT 'customer';

ALTER TABLE `dish`
  ADD COLUMN `category_id` INT DEFAULT NULL,
  ADD COLUMN `stock` INT DEFAULT 0,
  ADD COLUMN `sales` INT DEFAULT 0,
  ADD COLUMN `available_from` DATETIME DEFAULT NULL,
  ADD COLUMN `available_to` DATETIME DEFAULT NULL,
  ADD FOREIGN KEY (`category_id`) REFERENCES `category`(`id`);

ALTER TABLE `orders`
  ADD COLUMN `address_id` INT DEFAULT NULL,
  ADD COLUMN `pay_type` ENUM('wechat','alipay','cash') DEFAULT 'wechat',
  ADD COLUMN `pay_time` DATETIME DEFAULT NULL,
  ADD COLUMN `remark` VARCHAR(255) DEFAULT NULL,
  ADD COLUMN `cancel_reason` VARCHAR(255) DEFAULT NULL,
  ADD FOREIGN KEY (`address_id`) REFERENCES `address`(`id`);

-- ========== Shop 表与 image 字段为 LONGTEXT（用于保存 base64 图片） ==========
-- 如果表不存在，则创建。如果已存在，则确保 image 为 LONGTEXT
CREATE TABLE IF NOT EXISTS `shop` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(128) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `image` LONGTEXT DEFAULT NULL,
  `merchant_id` INT NOT NULL,
  `status` ENUM('pending','active','rejected') DEFAULT 'pending',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 如果已经存在 shop 表但 image 列不是 LONGTEXT，尝试修改列类型（在你的 MySQL 中执行）
ALTER TABLE `shop` MODIFY COLUMN `image` LONGTEXT DEFAULT NULL;
