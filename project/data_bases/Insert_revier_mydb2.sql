	SELECT * FROM mydb2.location;
    
    INSERT INTO location (location_id, place_name, latitude, longitude) VALUES
('LOC101', 'มทส', 14.88, 102.01),
('LOC102', 'Terminal21', 14.98, 102.08),
('LOC103', 'Central Korat', 14.97, 102.09),
('LOC104', 'The Mall Korat', 14.96, 102.10);

INSERT INTO booking 
(booking_id, customer_id, driver_id, pickup_location_id, dest_location_id, distance_km, duration_min, final_fare, status)
VALUES

-- 🔥 D001
('B101', 'C001', 'D001', 'LOC101', 'LOC102', 3.5, 10, 60, 'completed'),
('B102', 'C002', 'D001', 'LOC102', 'LOC103', 2.0, 8, 50, 'completed'),

-- 🔥 D002
('B103', 'C003', 'D002', 'LOC103', 'LOC104', 4.0, 15, 80, 'completed'),
('B104', 'C004', 'D002', 'LOC101', 'LOC103', 3.0, 12, 65, 'completed'),

-- 🔥 D003
('B105', 'C002', 'D003', 'LOC102', 'LOC104', 5.0, 18, 90, 'completed'),
('B106', 'C003', 'D003', 'LOC104', 'LOC101', 2.5, 9, 55, 'completed');

INSERT INTO review 
(review_id, booking_id, customer_id, driver_id, rating, description, reviewed_at)
VALUES

-- 🔥 D001
('R101', 'B101', 'C001', 'D001', 5, 'ขับดีมาก สุภาพ', NOW()),booking
('R102', 'B102', 'C002', 'D001', 4, 'บริการดี', NOW()),

-- 🔥 D002
('R103', 'B103', 'C003', 'D002', 3, 'ขับธรรมดา', NOW()),
('R104', 'B104', 'C004', 'D002', 5, 'ดีมาก ประทับใจ', NOW()),

-- 🔥 D003
('R105', 'B105', 'C002', 'D003', 4, 'รถสะอาด', NOW()),
('R106', 'B106', 'C003', 'D003', 2, 'ขับเร็วไปนิด', NOW());


-- เพิ่มคอลัมมาเลือกไว้ รถมอไซ๖ืหือรถยนต์
ALTER TABLE vehicle 
ADD COLUMN category VARCHAR(20);

UPDATE vehicle SET category = 'รถยนต์' WHERE driver_id IN ('D001','D005');

UPDATE vehicle SET category = 'มอไซต์' WHERE driver_id IN ('D002','D003','D004');



--  //////////////////////////////////// เพิ่ม review ////////////////////////////////////
INSERT INTO booking 
(booking_id, customer_id, driver_id, pickup_location_id, dest_location_id)
VALUES
('B006', 'C001', 'D001', 'LOC001', 'LOC002'),
('B007', 'C002', 'D002', 'LOC002', 'LOC003'),
('B008', 'C001', 'D003', 'LOC003', 'LOC004'),
('B009', 'C002', 'D004', 'LOC001', 'LOC003'),
('B010', 'C001', 'D005', 'LOC002', 'LOC004');

INSERT INTO review 
(review_id, booking_id, customer_id, rating, description, reviewed_at, driver_id)
VALUES
('R301', 'B003', 'C001', 5, 'ขับดีมาก สุภาพ ตรงเวลา', NOW(), 'D001'),
('R302', 'B004', 'C002', 4, 'บริการดี รถสะอาด', NOW(), 'D002'),
('R303', 'B005', 'C001', 3, 'โอเค แต่ช้าไปนิด', NOW(), 'D003'),
('R304', 'B006', 'C002', 5, 'ประทับใจมากครับ', NOW(), 'D004'),
('R305', 'B07', 'C001', 4, 'ขับปลอดภัย นั่งสบาย', NOW(), 'D005');

INSERT INTO review 
(review_id, booking_id, customer_id, rating, description, reviewed_at, driver_id)
VALUES
('R306', 'B006', 'C002', 5, 'สุดยอดมาก', NOW(), 'D001'),
('R307', 'B007', 'C001', 3, 'พอใช้ได้', NOW(), 'D002'),
('R308', 'B008', 'C002', 2, 'รอนานไปหน่อย', NOW(), 'D003'),
('R309', 'B009', 'C001', 5, 'ดีมากๆ', NOW(), 'D004'),
('R310', 'B010', 'C002', 4, 'โอเคครับ', NOW(), 'D005');