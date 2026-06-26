CREATE Schema model3;
-- สร้างตารางแรก 1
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
insert into model3.manufacturer(mid,mname,City) values 
('1','Apple','BKK'),
('2','Meji','Korat'),
('3','Nintendo','BKK'),
('4','bisket','NUM'),
('5','BK_fastfoot','SUT');

insert into model3.product(pid,pname,price,Type,instock,mid) values 
('1','iPhone',50000,'Technology',10,'1'), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
('2','Nintendo',10000,'Technology',5,'3'), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
('3','Milk',10,'Food',50,'2'), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
('4','CPU',5000,'Technology',100,'4'),
('5','SUKEE',5000,'Food',20,'5');

-- ------------ ตารางบนสร้างเพื่อให้มีข้อมูล----------------------------------------------------------
SET SQL_SAFE_UPDATES = 0; -- คำสั่งไว้ปิด safe มันจะป้องกันไม่ให่ลบข้อมูลที่ไม่ใช่ FK
-- 3-2-1
	UPDATE model3.product
	SET pname='iphone11'
	WHERE pid=1;
-- 3-2-2
UPDATE Model3.manufacturer
set  city = 'Rayong'
where mid=2;

-- 3-2-3
update Model3.product
set instock = 0
where pid=2;

-- 3-2-4
update model3.product 
set Type = 'Food', 
	instock = 300,
    pname = 'Drink'
where pid=3;

-- --------------------------------------------------------------------
-- --- 3-2 ถ้ามีคำสังแก้ iPhone เป็น 20 ชิ้น
UPDATE Product 
SET
 instock = 20
WHERE
 Type = 'Technology';
-- ตอบ ถ้าจะแก้แค่ iphon มันจำเ็นต้องระบุ column ที่เป็น primary key เพราะ ถ้ารันมันจะเพิ่ม คำว่า ‘Technology’ 
-- ในคอลัม type และ instock ในเฉพาะคอลัม instock

-- วิธีแก้ 
update model3.product 
set instock=20
where pid=1;



