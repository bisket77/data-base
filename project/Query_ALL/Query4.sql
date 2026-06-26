-- ============================================================
-- Ride Hailing Database — 3NF Schema
-- ============================================================

-- Schema: ride_hailing_customer
CREATE SCHEMA IF NOT EXISTS ride_hailing_customer
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

-- Schema: mydb (driver-side tables)
CREATE SCHEMA IF NOT EXISTS mydb
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE ride_hailing_customer;

-- ============================================================
-- 1. account
-- ============================================================
CREATE TABLE account (
  account_id       VARCHAR(45)  NOT NULL,
  username         VARCHAR(50)  NOT NULL,
  encoded_password VARCHAR(255) NOT NULL,
  created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status           ENUM('active', 'suspended', 'deleted') NOT NULL DEFAULT 'active',

  PRIMARY KEY (account_id),
  UNIQUE KEY uq_account_username (username)
) ENGINE=InnoDB;

-- ============================================================
-- 2. customer
-- ============================================================
CREATE TABLE customer (
  customer_id VARCHAR(45)  NOT NULL,
  account_id  VARCHAR(45)  NOT NULL,
  first_name  VARCHAR(100) NOT NULL,
  last_name   VARCHAR(100) NOT NULL,
  phone       VARCHAR(20)  NOT NULL,
  email       VARCHAR(150) NOT NULL,
  gender      ENUM('male', 'female', 'other', 'prefer_not_to_say') NOT NULL DEFAULT 'prefer_not_to_say',
  birthday    DATE         NULL,

  PRIMARY KEY (customer_id),
  UNIQUE KEY uq_customer_account (account_id),
  UNIQUE KEY uq_customer_phone   (phone),
  UNIQUE KEY uq_customer_email   (email),

  CONSTRAINT fk_customer_account
    FOREIGN KEY (account_id) REFERENCES account (account_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- 3. promotion
-- ============================================================
CREATE TABLE promotion (
  promotion_id   VARCHAR(45)    NOT NULL,
  promotion_name VARCHAR(150)   NOT NULL,
  promotion_desc TEXT           NULL,
  discount_type  ENUM('fixed', 'percentage') NOT NULL DEFAULT 'fixed',
  discount_value DECIMAL(10, 2) NOT NULL,
  min_fare       DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
  valid_from     DATETIME       NOT NULL,
  valid_until    DATETIME       NOT NULL,
  max_usage      INT UNSIGNED   NOT NULL DEFAULT 1,

  PRIMARY KEY (promotion_id),
  INDEX idx_promotion_dates (valid_from, valid_until)
) ENGINE=InnoDB;

-- ============================================================
-- 4. booking
-- ============================================================
CREATE TABLE booking (
  booking_id   VARCHAR(45)    NOT NULL,
  customer_id  VARCHAR(45)    NOT NULL,
  promotion_id VARCHAR(45)    NULL,        -- nullable: ไม่จำเป็นต้องมีโปรโมชัน
  destination  VARCHAR(255)   NOT NULL,
  dest_start   DECIMAL(10, 7) NOT NULL,
  dest_last    DECIMAL(10, 7) NOT NULL,
  distance_km  DECIMAL(8, 2)  NULL,
  final_fare   DECIMAL(10, 2) NULL,
  booked_at    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status       ENUM('pending', 'confirmed', 'in_progress', 'completed', 'cancelled') NOT NULL DEFAULT 'pending',

  PRIMARY KEY (booking_id),
  INDEX idx_booking_customer  (customer_id),
  INDEX idx_booking_status    (status),
  INDEX idx_booking_booked_at (booked_at),

  CONSTRAINT fk_booking_customer
    FOREIGN KEY (customer_id)  REFERENCES customer  (customer_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,

  CONSTRAINT fk_booking_promotion
    FOREIGN KEY (promotion_id) REFERENCES promotion (promotion_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- ============================================================
-- 5. payment_method
-- ============================================================
CREATE TABLE payment_method (
  payment_method_id VARCHAR(45)  NOT NULL,
  customer_id       VARCHAR(45)  NOT NULL,
  method_type       ENUM('credit_card', 'debit_card', 'promptpay', 'wallet', 'cash') NOT NULL,
  provider          VARCHAR(100) NULL,
  account_number    VARCHAR(50)  NULL,
  created_at        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,

  PRIMARY KEY (payment_method_id),
  INDEX idx_pm_customer (customer_id),

  CONSTRAINT fk_pm_customer
    FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 6. payment
-- ============================================================
CREATE TABLE payment (
  payment_id        VARCHAR(45)    NOT NULL,
  payment_method_id VARCHAR(45)    NOT NULL,
  booking_id        VARCHAR(45)    NOT NULL,
  amount            DECIMAL(10, 2) NOT NULL,
  paid_at           DATETIME       NULL,
  status            ENUM('pending', 'paid', 'failed', 'refunded') NOT NULL DEFAULT 'pending',
  transaction_ref   VARCHAR(100)   NULL,

  PRIMARY KEY (payment_id),
  UNIQUE KEY uq_payment_booking (booking_id),   -- 1 booking : 1 payment
  INDEX idx_payment_status (status),

  CONSTRAINT fk_payment_booking
    FOREIGN KEY (booking_id)        REFERENCES booking        (booking_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,

  CONSTRAINT fk_payment_method
    FOREIGN KEY (payment_method_id) REFERENCES payment_method (payment_method_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- 7. review
-- ============================================================
CREATE TABLE review (
  review_id         VARCHAR(45) NOT NULL,
  payment_id        VARCHAR(45) NOT NULL,
  rating            TINYINT UNSIGNED NOT NULL,
  description       TEXT        NULL,
  reviewed_at       DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,

  PRIMARY KEY (review_id),
  UNIQUE KEY uq_review_payment (payment_id),    -- 1 payment : 1 review

  CONSTRAINT fk_review_payment
    FOREIGN KEY (payment_id) REFERENCES payment (payment_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- driver-side tables (schema: mydb)
-- ============================================================
USE mydb;

-- ============================================================
-- 8. driver
-- ============================================================
CREATE TABLE driver (
  iddriver                  VARCHAR(45) NOT NULL,
  first_name                VARCHAR(45) NULL,
  last_name                 VARCHAR(45) NULL,
  status                    ENUM('pending', 'confirmed', 'in_progress', 'completed', 'cancelled') NOT NULL,
  phone_number              VARCHAR(20) NOT NULL,
  created_at                DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  bank_account_id           VARCHAR(45) NOT NULL,
  payment_method_payment_method_id VARCHAR(45) NOT NULL,
  account_account_id        VARCHAR(45) NOT NULL,

  PRIMARY KEY (iddriver),

  CONSTRAINT fk_driver_payment_method
    FOREIGN KEY (payment_method_payment_method_id)
    REFERENCES ride_hailing_customer.payment_method (payment_method_id)
    ON UPDATE NO ACTION ON DELETE NO ACTION,

  CONSTRAINT fk_driver_account
    FOREIGN KEY (account_account_id)
    REFERENCES ride_hailing_customer.account (account_id)
    ON UPDATE NO ACTION ON DELETE NO ACTION
) ENGINE=InnoDB;

-- ============================================================
-- 9. vehicle
-- ============================================================
CREATE TABLE vehicle (
  idvehicle      VARCHAR(45) NOT NULL,
  vehicle_type   VARCHAR(45) NOT NULL,
  license_number VARCHAR(45) NOT NULL,
  driver_iddriver VARCHAR(45) NOT NULL,

  PRIMARY KEY (idvehicle),

  CONSTRAINT fk_vehicle_driver
    FOREIGN KEY (driver_iddriver) REFERENCES driver (iddriver)
    ON UPDATE NO ACTION ON DELETE NO ACTION
) ENGINE=InnoDB;

-- ============================================================
-- 10. driver_has_booking  (junction table)
-- ============================================================
CREATE TABLE driver_has_booking (
  driver_iddriver    VARCHAR(45) NOT NULL,
  booking_booking_id VARCHAR(45) NOT NULL,

  PRIMARY KEY (driver_iddriver, booking_booking_id),

  CONSTRAINT fk_driver_has_booking_driver
    FOREIGN KEY (driver_iddriver)
    REFERENCES driver (iddriver)
    ON UPDATE NO ACTION ON DELETE NO ACTION,

  CONSTRAINT fk_driver_has_booking_booking
    FOREIGN KEY (booking_booking_id)
    REFERENCES ride_hailing_customer.booking (booking_id)
    ON UPDATE NO ACTION ON DELETE NO ACTION
) ENGINE=InnoDB;
