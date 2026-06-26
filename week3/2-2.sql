CREATE Schema model2;
use model2;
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

-- แทรกข้อมูลลงใน คอลัม แบบไม่มี AI 
insert into model2.manufacturer(mid,mname,City) values 
(6,'NovaTech','Bangkok'),
(7,'GreenFarm','Korat'),
(8,'GameWorld','Tokyo'),
(9,'SiliconCore','Chiangmai'),
(10,'SUT_FoodLab','SUT');
insert into model2.product(pid,pname,price,Type,instock,mid) values 
(6,'SkyPhone',38000,'Technology',15,6),
(7,'GameBoxX',18000,'Technology',7,8),
(8,'OrganicMilk',30,'Food',60,7),
(9,'NanoProcessor',9000,'Technology',35,9),
(10,'SpicyNoodle',55,'Food',120,10);
-- ใหนักศึกษาจับคูความสัมพันธของขอมูลใหถูกตอง
-- --------------------------------------------------------------------
-- กรณี่ที่ จะใส่ AI ต้องทำการสร้างตัสที่เราจะอ้างอิงก่อนแล้วไม่ต้องใส่ id 
-- ตารางที่จะอ้างอิง แต่ตารางที่เราจะดึงข้อมูลผู้ผลิตต้องใส่ mid เพื่ออ้างไปว่ามันคือเลข id อะไร
-- insert into model.manufacturer(mname,City) values 
-- ('Apple','BKK'),
-- ('Meji','Korat'),
-- ('Nintendo','BKK');

-- insert into model.product(pname,price,Type,instock,mid) values 
-- ('iPhone',50000,'Technology',10,1), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
-- ('Nintendo',10000,'Technology',5,3), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
-- ('Milk',10,'Food',50,2); -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
-- สร้างความสัมพันธ์
-- --------------------------------------------------------------------

-- เพิ่มอีก 2 ทั้งคู่ ชื่ออะไรก็ได้ตัวเอง
insert into model2.manufacturer(mid,mname,City) values 
(4,'bisket','NUM'),
(5,'BK_fastfoot','SUT');

insert into model2.product(pid,pname,price,Type,instock,mid) values 
(4,'CPU',5000,'Technology',100,'4'),
(5,'SUKEE',5000,'Food',20,'5');


-- ใส่ใหม่  5 ตัว ทั้งคู่ ชื่ออะไรก็ได้ตัวเอง 1 ครั้งต่อตาราง
insert into model2.manufacturer(mid,mname,City) values 
('1','Apple','BKK'),
('2','Meji','Korat'),
('3','Nintendo','BKK'),
('4','bisket','NUM'),
('5','BK_fastfoot','SUT');

insert into model2.product(pid,pname,price,Type,instock,mid) values 
('1','iPhone',50000,'Technology',10,'1'), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
('2','Nintendo',10000,'Technology',5,'3'), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
('3','Milk',10,'Food',50,'2'), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
('4','CPU',5000,'Technology',100,'4'),
('5','SUKEE',5000,'Food',20,'5');







