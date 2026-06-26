create schema model4;
use model4;
CREATE TABLE Product(
pid varchar(45) PRIMARY KEY, -- AUTO_INCREMENT
pname varchar(45),
price int,
Type varchar(45),
instock int
);
-- สร้างตาราง 2
create table Manufacturer(
mid varchar(45) primary key ,-- AUTO_INCREMENT
mname varchar(45),
City varchar(45)
);

-- สร้างความสัมพันกับ ตารางแรก
alter table product
add column mid varchar(45),
add foreign key(mid) references manufacturer(mid);

-- ใส่ใหม่  5 ตัว ทั้งคู่ ชื่ออะไรก็ได้ตัวเอง 1 ครั้งต่อตาราง
insert into model4.manufacturer(mid,mname,City) values 
('1','Apple','BKK'),
('2','Meji','Korat'),
('3','Nintendo','BKK'),
('4','bisket','NUM'),
('5','BK_fastfoot','SUT'),
(6,'NovaTech','Bangkok'),
(7,'GreenFarm','Korat'),
(8,'GameWorld','Tokyo'),
(9,'SiliconCore','Chiangmai'),
(10,'SUT_FoodLab','SUT');
insert into model4.product(pid,pname,price,Type,instock,mid) values 
('1','iPhone',50000,'Technology',10,'1'), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
('2','Nintendo',10000,'Technology',5,'3'), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
('3','Milk',10,'Food',50,'2'), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
('4','CPU',5000,'Technology',100,'4'),
('5','SUKEE',5000,'Food',20,'5'),
(6,'SkyPhone',38000,'Technology',15,6),
(7,'GameBoxX',18000,'Technology',7,8),
(8,'OrganicMilk',30,'Food',60,7),
(9,'NanoProcessor',9000,'Technology',35,9),
(10,'SpicyNoodle',55,'Food',120,10);


-- --------------------------------------------------------------------
-- 3-2-1
SET SQL_SAFE_UPDATES = 0; -- คำสั่งไว้ปิด safe มันจะป้องกันไม่ให่ลบข้อมูลที่ไม่ใช่ FK

UPDATE model4.product
SET pname= 'iphone11'
WHERE pid = 1;

-- 3-2-2
UPDATE Model4.manufacturer
set  city = 'Rayong'
where mid=2;

-- 3-2-3
update model4.product
set instock = 0
where pid=2;

-- 3-2-4
update model4.product 
set Type = 'Food', 
	instock = 300,
    pname = 'Drink'
where pid=3;
-- --------------------------------------------------------------------
-- ถ้ามีคำสังแก้ iPhone เป็น 20 ชิ้น
UPDATE Product 
SET
 instock = 20
WHERE
 Type = 'Technology';
 
 -- การอัพดกตควรเป็น Id
 
-- ตอบ ถ้าจะแก้แค่ iphon มันจำเ็นต้องระบุ column ที่เป็น primary key เพราะ ถ้ารันมันจะเพิ่ม คำว่า ‘Technology’ 
-- ในคอลัม type และ instock ในเฉพาะคอลัม instock

-- วิธีแก้ 
update model4.product 
set instock=20
where pid=1;

-- ---- 3-3-1 ----------------------------------------------------------------
select * FROM product  -- จะดูตาราวง
WHERE instock = 0;

SET SQL_SAFE_UPDATES = 0; -- คำสั่งไว้ปิด safe มันจะป้องกันไม่ให่ลบข้อมูลที่ไม่ใช่ FK
SET SQL_SAFE_UPDATES = 1;--  คำสั่งงเปิด
-- 3-3-1
DELETE FROM model4.product
WHERE instock = 0;
-- ---- 3-3-2----------------------------------------------------------------
select * FROM product  -- จะดูตาราวง
WHERE instock > 30;

delete From model4.product
where instock > 30;
-- - ---- 3-3-3- ------------------------------------
delete from model4.product
WHERE  type = 'Technology'
order by pname
LIMIT 2 ;
-- - ---- 3-3-4- ------------------------------------
delete From model4.manufacturer
where city = 'Rayong';

-- --3.3-5-----------delete all------------------
delete from product ;
TRUNCATE TABLE product; 
-- ✔ รีเซ็ต AUTO_INCREMENT เร็วกว่า







