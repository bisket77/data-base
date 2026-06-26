create schema model; -- อย่าลืม set ตาราง
-- สร้างตารางแรก 1
CREATE TABLE Product(
pid int PRIMARY KEY, -- AUTO_INCREMENT
pname varchar(45),
price int,
Type varchar(45),
instock int
);
-- สร้างตาราง 2
create table Manufacturer(
mid int primary key ,-- AUTO_INCREMENT
mname varchar(45),
City varchar(45)
);

-- สร้างความสัมพันกับ ตารางแรก
alter table product
add column mid int(45),
add foreign key(mid) references manufacturer(mid);

-- แทรกข้อมูลลงใน คอลัม แบบไม่มี AI 
insert into model.product(pid,pname,price,Type,instock,mid) values 
(1,'iPhone',50000,'Technology',10,1), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
(2,'Nintendo',10000,'Technology',5,3), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
(3,'Milk',10,'Food',50,2); -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต

insert into model.manufacturer(mid,mname,City) values 
(1,'Apple','BKK'),
(2,'Meji','Korat'),
(3,'Nintendo','BKK');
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
insert into model.manufacturer(mid,mname,City) values 
(4,'bisket','NUM'),
(5,'BK_fastfoot','SUT');

insert into model.product(pid,pname,price,Type,instock,mid) values 
(4,'CPU',5000,'Technology',100,4),
(5,'SUKEE',5000,'Food',20,5);

-- ใส่ใหม่  5 ตัว ทั้งคู่ ชื่ออะไรก็ได้ตัวเอง 1 ครั้งต่อตาราง
insert into model.manufacturer(mid,mname,City) values 
(1,'Apple','BKK'),
(2,'Meji','Korat'),
(3,'Nintendo','BKK'),
(4,'bisket','NUM'),
(5,'BK_fastfoot','SUT');

insert into modewl.product(pid,pname,price,Type,instock,mid) values 
(1,'iPhone',50000,'Technology',10,1), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
(2,'Nintendo',10000,'Technology',5,3), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
(3,'Milk',10,'Food',50,2), -- ตัวเลขตัวสุดท้ายอ้างไปถึงที่อยู่ของผู้ผลิต
(4,'CPU',5000,'Technology',100,4),
(5,'SUKEE',5000,'Food',20,5);









