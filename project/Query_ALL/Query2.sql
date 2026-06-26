-- ============================================================
--  Ride-Hailing System : Customer Database
--  Database : MySQL 8.0+
-- ============================================================

CREATE DATABASE IF NOT EXISTS ride_hailing_customer
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE ride_hailing_customer;

-- ------------------------------------------------------------
-- 1. ACCOUNT
--    เก็บข้อมูล Login ของลูกค้า
-- ------------------------------------------------------------
CREATE TABLE account (
    account_id       INT            UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    username         VARCHAR(50)    NOT NULL UNIQUE,
    encoded_password VARCHAR(255)   NOT NULL,
    created_at       DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status           ENUM('active', 'suspended', 'deleted')
                                   NOT NULL DEFAULT 'active'
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 2. CUSTOMER
--    ข้อมูลส่วนตัวของลูกค้า
-- ------------------------------------------------------------
CREATE TABLE customer (
    customer_id  INT          UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    account_id   INT          UNSIGNED NOT NULL UNIQUE,
    first_name   VARCHAR(100) NOT NULL,
    last_name    VARCHAR(100) NOT NULL,
    phone        VARCHAR(20)  NOT NULL UNIQUE,
    email        VARCHAR(150) NOT NULL UNIQUE,
    gender       ENUM('male', 'female', 'other', 'prefer_not_to_say')
                              NOT NULL DEFAULT 'prefer_not_to_say',
    birthday     DATE,

    CONSTRAINT fk_customer_account
        FOREIGN KEY (account_id) REFERENCES account (account_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 3. PAYMENT_METHOD
--    ช่องทางชำระเงินที่ลูกค้าผูกไว้
-- ------------------------------------------------------------
CREATE TABLE payment_method (
    payment_method_id  INT          UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id        INT          UNSIGNED NOT NULL,
    method_type        ENUM('credit_card', 'debit_card', 'promptpay',
                            'wallet', 'cash')
                                   NOT NULL,
    provider           VARCHAR(100),                  -- เช่น Visa, KBank
    account_number     VARCHAR(50),                   -- เลขบัตร / เบอร์โทร
    is_default         TINYINT(1)  NOT NULL DEFAULT 0,
    created_at         DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_pm_customer
        FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 4. PROMOTION
--    โค้ดส่วนลดและเงื่อนไขการใช้งาน
-- ------------------------------------------------------------
CREATE TABLE promotion (
    promotion_id       INT            UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    promotion_name     VARCHAR(150)   NOT NULL,
    promotion_desc     TEXT,
    discount_type      ENUM('fixed', 'percentage') NOT NULL DEFAULT 'fixed',
    discount_value     DECIMAL(10,2)  NOT NULL,
    min_fare           DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
    valid_from         DATETIME       NOT NULL,
    valid_until        DATETIME       NOT NULL,
    max_usage          INT            UNSIGNED NOT NULL DEFAULT 1,

    CONSTRAINT chk_promotion_dates CHECK (valid_until > valid_from)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 5. BOOKING
--    คำสั่งเรียกรถแต่ละครั้ง (Entity หลัก)
-- ------------------------------------------------------------
CREATE TABLE booking (
    booking_id       INT            UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id      INT            UNSIGNED NOT NULL,
    promotion_id     INT            UNSIGNED,               -- optional
    pickup_point     VARCHAR(255)   NOT NULL,
    pickup_lat       DECIMAL(10,7)  NOT NULL,
    pickup_lng       DECIMAL(10,7)  NOT NULL,
    destination      VARCHAR(255)   NOT NULL,
    dest_lat         DECIMAL(10,7)  NOT NULL,
    dest_lng         DECIMAL(10,7)  NOT NULL,
    distance_km      DECIMAL(8,2),
    duration_min     DECIMAL(6,2),
    fare_estimate    DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
    final_fare       DECIMAL(10,2),
    booked_at        DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status           ENUM('pending', 'confirmed', 'in_progress',
                          'completed', 'cancelled')
                                   NOT NULL DEFAULT 'pending',

    CONSTRAINT fk_booking_customer
        FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_booking_promotion
        FOREIGN KEY (promotion_id) REFERENCES promotion (promotion_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 6. PAYMENT
--    รายการชำระเงินสำหรับแต่ละ Booking (1:1)
-- ------------------------------------------------------------
CREATE TABLE payment (
    payment_id         INT            UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    booking_id         INT            UNSIGNED NOT NULL UNIQUE,  -- 1:1
    payment_method_id  INT            UNSIGNED NOT NULL,
    amount             DECIMAL(10,2)  NOT NULL,
    paid_at            DATETIME,
    status             ENUM('pending', 'paid', 'failed', 'refunded')
                                      NOT NULL DEFAULT 'pending',
    transaction_ref    VARCHAR(100),

    CONSTRAINT fk_payment_booking
        FOREIGN KEY (booking_id) REFERENCES booking (booking_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_payment_method
        FOREIGN KEY (payment_method_id) REFERENCES payment_method (payment_method_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 7. REVIEW
--    รีวิวหลังจบการเดินทาง (1 Booking = 1 Review)
-- ------------------------------------------------------------
CREATE TABLE review (
    review_id    INT       UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    booking_id   INT       UNSIGNED NOT NULL UNIQUE,            -- 1:1
    customer_id  INT       UNSIGNED NOT NULL,
    rating       TINYINT   UNSIGNED NOT NULL,
    description  TEXT,
    reviewed_at  DATETIME  NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),

    CONSTRAINT fk_review_booking
        FOREIGN KEY (booking_id) REFERENCES booking (booking_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_review_customer
        FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
--  INDEXES  (เพิ่ม performance สำหรับ query ที่ใช้บ่อย)
-- ============================================================
CREATE INDEX idx_booking_customer   ON booking (customer_id);
CREATE INDEX idx_booking_status     ON booking (status);
CREATE INDEX idx_booking_booked_at  ON booking (booked_at);
CREATE INDEX idx_payment_status     ON payment (status);
CREATE INDEX idx_pm_customer        ON payment_method (customer_id);
CREATE INDEX idx_review_customer    ON review (customer_id);
CREATE INDEX idx_promotion_dates    ON promotion (valid_from, valid_until);

-- ============================================================
--  SAMPLE DATA  (ตัวอย่างข้อมูลเริ่มต้น)
-- ============================================================

-- Account
INSERT INTO account (username, encoded_password) VALUES
  ('somchai01',  '$2b$12$sampleHashedPassword001'),
  ('nattaya02',  '$2b$12$sampleHashedPassword002');

-- Customer
INSERT INTO customer (account_id, first_name, last_name, phone, email, gender, birthday) VALUES
  (1, 'สมชาย', 'ใจดี',   '0812345678', 'somchai@email.com',  'male',   '1995-06-15'),
  (2, 'ณัฐยา', 'สุขใส',  '0898765432', 'nattaya@email.com',  'female', '1998-11-30');

-- Payment Method
INSERT INTO payment_method (customer_id, method_type, provider, account_number, is_default) VALUES
  (1, 'promptpay',   'PromptPay', '0812345678', 1),
  (1, 'credit_card', 'Visa',      '**** 4242',  0),
  (2, 'wallet',      'TrueMoney', 'nattaya@email.com', 1);

-- Promotion
INSERT INTO promotion (promotion_name, promotion_desc, discount_type, discount_value, min_fare, valid_from, valid_until, max_usage) VALUES
  ('NEWUSER50',  'ส่วนลดผู้ใช้ใหม่ 50 บาท', 'fixed',      50.00, 100.00, '2025-01-01 00:00:00', '2025-12-31 23:59:59', 1),
  ('SAVE10PCT',  'ลด 10% ทุกการเดินทาง',     'percentage', 10.00,  80.00, '2025-03-01 00:00:00', '2025-06-30 23:59:59', 99);

-- Booking
INSERT INTO booking (customer_id, promotion_id, pickup_point, pickup_lat, pickup_lng,
                     destination, dest_lat, dest_lng, distance_km, duration_min,
                     fare_estimate, final_fare, status) VALUES
  (1, 1, 'เซ็นทรัล ลาดพร้าว', 13.8179, 100.5620,
         'สนามบินดอนเมือง',    13.9132, 100.6070,
         12.50, 30.00, 150.00, 100.00, 'completed'),
  (2, NULL, 'MBK Center', 13.7440, 100.5296,
            'ลุมพินีพาร์ค',    13.7305, 100.5418,
            3.20, 15.00, 85.00, 85.00, 'completed');

-- Payment
INSERT INTO payment (booking_id, payment_method_id, amount, paid_at, status, transaction_ref) VALUES
  (1, 1, 100.00, '2025-03-10 14:35:00', 'paid',    'TXN20250310001'),
  (2, 3,  85.00, '2025-03-11 09:20:00', 'paid',    'TXN20250311002');

-- Review
INSERT INTO review (booking_id, customer_id, rating, description) VALUES
  (1, 1, 5, 'คนขับสุภาพมาก ตรงเวลา แนะนำเลย'),
  (2, 2, 4, 'โดยรวมดี รถสะอาด');
  
  
