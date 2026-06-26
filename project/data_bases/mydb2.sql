-- ============================================================
--  Ride-Hailing System : Full Database (3NF)
--  Database : MySQL 8.0+
--  Updated  : เพิ่ม Driver, Vehicle, Bank Account
--             ปรับ PK/FK เป็น VARCHAR รองรับรหัสเช่น B6741990
--             ตรวจสอบและแก้ไขให้เป็น 3NF ครบถ้วน
-- ============================================================

CREATE DATABASE IF NOT EXISTS mydb2
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE mydb2;

-- ============================================================
--  3NF ANALYSIS (ชุดเดิม)
-- ============================================================
--
--  1NF  ✅  ทุกตารางมี PK, ทุก column เก็บ atomic value
--
--  2NF  ✅  ทุก non-key attribute ขึ้นกับ PK ทั้งหมด
--            (ไม่มี composite PK → ไม่มีปัญหา partial dependency)
--
--  3NF  ⚠️  พบ transitive dependency ที่ต้องแก้:
--
--    ❌ booking.pickup_point → pickup_lat, pickup_lng
--       ชื่อสถานที่ → พิกัด = transitive dependency
--       (ถ้า pickup_point เหมือนกัน แต่ lat/lng ต่างกัน = ข้อมูลขัดแย้ง)
--       → แก้: แยก location ออกเป็นตารางต่างหาก
--
--    ❌ payment_method.provider  (เช่น Visa, KBank)
--       method_type → provider ไม่ได้ขึ้นอยู่กับ payment_method_id โดยตรง
--       แต่ในระบบจริง provider อาจหลากหลายต่อ method_type ได้
--       → ยอมรับได้ (provider เป็น attribute ของแต่ละ record)
--
--    ❌ promotion: discount_value ขึ้นกับ discount_type ด้วย (business rule)
--       → ไม่ใช่ transitive ใน schema แค่ application logic
--
--  สรุปสิ่งที่แก้:
--    ✅ แยก location table (ป้องกัน lat/lng ขัดแย้งกัน)
--    ✅ เพิ่ม bank_account table (แยกข้อมูลธนาคาร Driver ออก)
--    ✅ เพิ่ม vehicle table
--    ✅ เพิ่ม driver table
--    ✅ เพิ่ม driver_has_booking (junction table)
--    ✅ ปรับ PK/FK ทุกตารางเป็น VARCHAR(20)
--
-- ============================================================

-- ------------------------------------------------------------
-- 0. LOCATION  (3NF fix: แยก lat/lng ออกจาก booking)
--    ป้องกัน transitive dependency: place_name → lat, lng
-- ------------------------------------------------------------
CREATE TABLE location (
    location_id   VARCHAR(20)    NOT NULL PRIMARY KEY,
    place_name    VARCHAR(255)   NOT NULL,
    latitude      DECIMAL(10,7)  NOT NULL,
    longitude     DECIMAL(10,7)  NOT NULL,
    district      VARCHAR(100),
    province      VARCHAR(100),
    CONSTRAINT uq_location_coords UNIQUE (latitude, longitude)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 1. ACCOUNT
--    เก็บข้อมูล Login — ใช้ร่วมกันระหว่าง Customer และ Driver
-- ------------------------------------------------------------
CREATE TABLE account (
    account_id        VARCHAR(20)  NOT NULL PRIMARY KEY,
    username          VARCHAR(50)  NOT NULL UNIQUE,
    encoded_password  VARCHAR(255) NOT NULL,
    created_at        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status            ENUM('active', 'suspended', 'deleted')
                                   NOT NULL DEFAULT 'active'
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 2. CUSTOMER
--    ข้อมูลส่วนตัวของลูกค้า
-- ------------------------------------------------------------
CREATE TABLE customer (
    customer_id  VARCHAR(20)  NOT NULL PRIMARY KEY,
    account_id   VARCHAR(20)  NOT NULL UNIQUE,
    first_name   VARCHAR(100) NOT NULL,
    last_name    VARCHAR(100) NOT NULL,
    phone        VARCHAR(20)  NOT NULL UNIQUE,
    email        VARCHAR(150) NOT NULL UNIQUE,
    gender       ENUM('male', 'female', 'other', 'prefer_not_to_say')
                              NOT NULL DEFAULT 'prefer_not_to_say',
    birthday     DATE,

    CONSTRAINT fk_customer_account
        FOREIGN KEY (account_id) REFERENCES account (account_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 3. PAYMENT_METHOD
--    ช่องทางชำระเงินของลูกค้า
-- ------------------------------------------------------------
CREATE TABLE payment_method (
    payment_method_id  VARCHAR(20)  NOT NULL PRIMARY KEY,
    customer_id        VARCHAR(20)  NOT NULL,
    method_type        ENUM('credit_card', 'debit_card', 'promptpay',
                            'wallet', 'cash') NOT NULL,
    provider           VARCHAR(100),        -- เช่น Visa, KBank, TrueMoney
    account_number     VARCHAR(50),         -- เลขบัตร / เบอร์โทร
    is_default         TINYINT(1)   NOT NULL DEFAULT 0,
    created_at         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_pm_customer
        FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 4. BANK_ACCOUNT  (3NF: แยกออกจาก Driver)
--    เก็บบัญชีธนาคารของ Driver แยกต่างหาก
--    (1 Driver อาจมีได้หลายบัญชี)
-- ------------------------------------------------------------
CREATE TABLE bank_account (
    bank_account_id  VARCHAR(20)  NOT NULL PRIMARY KEY,
    bank_name        VARCHAR(100) NOT NULL,   -- เช่น KBank, SCB, BBL
    account_number   VARCHAR(50)  NOT NULL UNIQUE,
    account_name     VARCHAR(200) NOT NULL,
    created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 5. VEHICLE
--    ข้อมูลรถของ Driver
-- ------------------------------------------------------------
CREATE TABLE vehicle (
    vehicle_id      VARCHAR(20)  NOT NULL PRIMARY KEY,
    vehicle_type    VARCHAR(45)  NOT NULL,   -- เช่น sedan, suv, motorcycle
    brand           VARCHAR(45)  NOT NULL,   -- เช่น Toyota, Honda
    model           VARCHAR(45)  NOT NULL,   -- เช่น Camry, Civic
    license_number  VARCHAR(45)  NOT NULL UNIQUE,
    driver_id       VARCHAR(20)  NOT NULL,   -- FK → driver (ตั้งหลัง driver)

    CONSTRAINT uq_vehicle_license UNIQUE (license_number)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 6. DRIVER
--    ข้อมูลคนขับ
-- ------------------------------------------------------------
CREATE TABLE driver (
    driver_id        VARCHAR(20)  NOT NULL PRIMARY KEY,
    account_id       VARCHAR(20)  NOT NULL UNIQUE,
    bank_account_id  VARCHAR(20),                     -- optional
    first_name       VARCHAR(100) NOT NULL,
    last_name        VARCHAR(100) NOT NULL,
    phone_number     VARCHAR(20)  NOT NULL UNIQUE,
    status           ENUM('active', 'inactive', 'suspended')
                                  NOT NULL DEFAULT 'active',
    created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_driver_account
        FOREIGN KEY (account_id) REFERENCES account (account_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_driver_bank
        FOREIGN KEY (bank_account_id) REFERENCES bank_account (bank_account_id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- FK จาก vehicle → driver (เพิ่มหลัง driver ถูก create)
ALTER TABLE vehicle
    ADD CONSTRAINT fk_vehicle_driver
        FOREIGN KEY (driver_id) REFERENCES driver (driver_id)
        ON UPDATE CASCADE ON DELETE RESTRICT;

-- ------------------------------------------------------------
-- 7. PROMOTION
--    โค้ดส่วนลดและเงื่อนไขการใช้งาน
-- ------------------------------------------------------------
CREATE TABLE promotion (
    promotion_id    VARCHAR(20)    NOT NULL PRIMARY KEY,
    promotion_name  VARCHAR(150)   NOT NULL,
    promotion_desc  TEXT,
    discount_type   ENUM('fixed', 'percentage') NOT NULL DEFAULT 'fixed',
    discount_value  DECIMAL(10,2)  NOT NULL,
    min_fare        DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
    valid_from      DATETIME       NOT NULL,
    valid_until     DATETIME       NOT NULL,
    max_usage       INT UNSIGNED   NOT NULL DEFAULT 1,

    CONSTRAINT chk_promotion_dates CHECK (valid_until > valid_from),
    CONSTRAINT chk_discount_value  CHECK (discount_value > 0)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 8. BOOKING  (Entity หลัก)
--    ใช้ location_id แทน lat/lng โดยตรง → แก้ 3NF
-- ------------------------------------------------------------
CREATE TABLE booking (
    booking_id        VARCHAR(20)   NOT NULL PRIMARY KEY,
    customer_id       VARCHAR(20)   NOT NULL,
    promotion_id      VARCHAR(20),                    -- optional
    pickup_location_id   VARCHAR(20) NOT NULL,
    dest_location_id     VARCHAR(20) NOT NULL,
    distance_km       DECIMAL(8,2),
    duration_min      DECIMAL(6,2),
    fare_estimate     DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    final_fare        DECIMAL(10,2),
    booked_at         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status            ENUM('pending', 'confirmed', 'in_progress',
                          'completed', 'cancelled')
                                    NOT NULL DEFAULT 'pending',

    CONSTRAINT fk_booking_customer
        FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_booking_promotion
        FOREIGN KEY (promotion_id) REFERENCES promotion (promotion_id)
        ON UPDATE CASCADE ON DELETE SET NULL,

    CONSTRAINT fk_booking_pickup
        FOREIGN KEY (pickup_location_id) REFERENCES location (location_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_booking_dest
        FOREIGN KEY (dest_location_id) REFERENCES location (location_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 9. DRIVER_HAS_BOOKING  (Junction Table)
--    Driver ↔ Booking : Many-to-Many
--    (1 Booking มี Driver 1 คน แต่ Driver รับได้หลาย Booking)
--    เก็บ assigned_at และ status เพื่อ track การรับงาน
-- ------------------------------------------------------------
CREATE TABLE driver_has_booking (
    driver_id    VARCHAR(20)  NOT NULL,
    booking_id   VARCHAR(20)  NOT NULL,
    assigned_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status       ENUM('assigned', 'picked_up', 'completed', 'cancelled')
                              NOT NULL DEFAULT 'assigned',

    PRIMARY KEY (driver_id, booking_id),

    CONSTRAINT fk_dhb_driver
        FOREIGN KEY (driver_id) REFERENCES driver (driver_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_dhb_booking
        FOREIGN KEY (booking_id) REFERENCES booking (booking_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 10. PAYMENT  (1:1 กับ Booking)
-- ------------------------------------------------------------
CREATE TABLE payment (
    payment_id         VARCHAR(20)   NOT NULL PRIMARY KEY,
    booking_id         VARCHAR(20)   NOT NULL UNIQUE,
    payment_method_id  VARCHAR(20)   NOT NULL,
    amount             DECIMAL(10,2) NOT NULL,
    paid_at            DATETIME,
    status             ENUM('pending', 'paid', 'failed', 'refunded')
                                     NOT NULL DEFAULT 'pending',
    transaction_ref    VARCHAR(100),

    CONSTRAINT fk_payment_booking
        FOREIGN KEY (booking_id) REFERENCES booking (booking_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_payment_method
        FOREIGN KEY (payment_method_id) REFERENCES payment_method (payment_method_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 11. REVIEW  (1:1 กับ Booking)
-- ------------------------------------------------------------
CREATE TABLE review (
    review_id    VARCHAR(20)  NOT NULL PRIMARY KEY,
    booking_id   VARCHAR(20)  NOT NULL UNIQUE,
    customer_id  VARCHAR(20)  NOT NULL,
    rating       TINYINT UNSIGNED NOT NULL,
    description  TEXT,
    reviewed_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),

    CONSTRAINT fk_review_booking
        FOREIGN KEY (booking_id) REFERENCES booking (booking_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT fk_review_customer
        FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
--  INDEXES
-- ============================================================
CREATE INDEX idx_booking_customer    ON booking (customer_id);
CREATE INDEX idx_booking_status      ON booking (status);
CREATE INDEX idx_booking_booked_at   ON booking (booked_at);
CREATE INDEX idx_payment_status      ON payment (status);
CREATE INDEX idx_pm_customer         ON payment_method (customer_id);
CREATE INDEX idx_review_customer     ON review (customer_id);
CREATE INDEX idx_promotion_dates     ON promotion (valid_from, valid_until);
CREATE INDEX idx_dhb_booking         ON driver_has_booking (booking_id);
CREATE INDEX idx_vehicle_driver      ON vehicle (driver_id);
CREATE INDEX idx_driver_status       ON driver (status);

-- ============================================================
--  SAMPLE DATA
-- ============================================================

-- Account (Customer)
INSERT INTO account (account_id, username, encoded_password) VALUES
  ('ACC001', 'somchai01', '$2b$12$sampleHashedPassword001'),
  ('ACC002', 'nattaya02', '$2b$12$sampleHashedPassword002');

-- Account (Driver)
INSERT INTO account (account_id, username, encoded_password) VALUES
  ('ACC003', 'driver_manop', '$2b$12$sampleHashedPassword003'),
  ('ACC004', 'driver_suda',  '$2b$12$sampleHashedPassword004');

-- Customer
INSERT INTO customer (customer_id, account_id, first_name, last_name, phone, email, gender, birthday) VALUES
  ('C001', 'ACC001', 'สมชาย', 'ใจดี',  '0812345678', 'somchai@email.com', 'male',   '1995-06-15'),
  ('C002', 'ACC002', 'ณัฐยา', 'สุขใส', '0898765432', 'nattaya@email.com', 'female', '1998-11-30');

-- Payment Method
INSERT INTO payment_method (payment_method_id, customer_id, method_type, provider, account_number, is_default) VALUES
  ('PM001', 'C001', 'promptpay',   'PromptPay', '0812345678',       1),
  ('PM002', 'C001', 'credit_card', 'Visa',      '**** 4242',        0),
  ('PM003', 'C002', 'wallet',      'TrueMoney', 'nattaya@email.com',1);

-- Bank Account
INSERT INTO bank_account (bank_account_id, bank_name, account_number, account_name) VALUES
  ('BA001', 'KBank',  '123-4-56789-0', 'มานพ รักงาน'),
  ('BA002', 'SCB',    '987-6-54321-0', 'สุดา วิ่งเร็ว');

-- Driver
INSERT INTO driver (driver_id, account_id, bank_account_id, first_name, last_name, phone_number, status) VALUES
  ('D001', 'ACC003', 'BA001', 'มานพ',  'รักงาน',  '0811111111', 'active'),
  ('D002', 'ACC004', 'BA002', 'สุดา',  'วิ่งเร็ว', '0822222222', 'active');

-- Vehicle
INSERT INTO vehicle (vehicle_id, vehicle_type, brand, model, license_number, driver_id) VALUES
  ('V001', 'sedan',      'Toyota', 'Camry', 'กข-1234 กรุงเทพ', 'D001'),
  ('V002', 'motorcycle', 'Honda',  'PCX',   'ขค-5678 นนทบุรี', 'D002');

-- Promotion
INSERT INTO promotion (promotion_id, promotion_name, promotion_desc, discount_type, discount_value, min_fare, valid_from, valid_until, max_usage) VALUES
  ('PROMO001', 'NEWUSER50', 'ส่วนลดผู้ใช้ใหม่ 50 บาท', 'fixed',      50.00, 100.00, '2025-01-01 00:00:00', '2025-12-31 23:59:59', 1),
  ('PROMO002', 'SAVE10PCT', 'ลด 10% ทุกการเดินทาง',    'percentage', 10.00,  80.00, '2025-03-01 00:00:00', '2025-06-30 23:59:59', 99);

-- Location
INSERT INTO location (location_id, place_name, latitude, longitude, district, province) VALUES
  ('LOC001', 'เซ็นทรัล ลาดพร้าว', 13.8179000, 100.5620000, 'ลาดพร้าว',  'กรุงเทพมหานคร'),
  ('LOC002', 'สนามบินดอนเมือง',   13.9132000, 100.6070000, 'ดอนเมือง',  'กรุงเทพมหานคร'),
  ('LOC003', 'MBK Center',         13.7440000, 100.5296000, 'ปทุมวัน',   'กรุงเทพมหานคร'),
  ('LOC004', 'ลุมพินีพาร์ค',      13.7305000, 100.5418000, 'ปทุมวัน',   'กรุงเทพมหานคร');

-- Booking
INSERT INTO booking (booking_id, customer_id, promotion_id, pickup_location_id, dest_location_id,
                     distance_km, duration_min, fare_estimate, final_fare, status) VALUES
  ('B001', 'C001', 'PROMO001', 'LOC001', 'LOC002', 12.50, 30.00, 150.00, 100.00, 'completed'),
  ('B002', 'C002', NULL,       'LOC003', 'LOC004',  3.20, 15.00,  85.00,  85.00, 'completed');

-- Driver Has Booking
INSERT INTO driver_has_booking (driver_id, booking_id, status) VALUES
  ('D001', 'B001', 'completed'),
  ('D002', 'B002', 'completed');

-- Payment
INSERT INTO payment (payment_id, booking_id, payment_method_id, amount, paid_at, status, transaction_ref) VALUES
  ('PAY001', 'B001', 'PM001', 100.00, '2025-03-10 14:35:00', 'paid', 'TXN20250310001'),
  ('PAY002', 'B002', 'PM003',  85.00, '2025-03-11 09:20:00', 'paid', 'TXN20250311002');

-- Review
INSERT INTO review (review_id, booking_id, customer_id, rating, description) VALUES
  ('R001', 'B001', 'C001', 5, 'คนขับสุภาพมาก ตรงเวลา แนะนำเลย'),
  ('R002', 'B002', 'C002', 4, 'โดยรวมดี รถสะอาด');
  
  SELECT * FROM mydb2.booking;

ALTER TABLE booking
ADD CONSTRAINT fk_booking_driver
FOREIGN KEY (driver_id) REFERENCES driver(driver_id)
ON UPDATE CASCADE
ON DELETE SET NULL;