DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS membersArchives;
DROP TRIGGER IF EXISTS before_members_insert;
DROP TRIGGER IF EXISTS before_members_update;
DROP TRIGGER IF EXISTS before_members_delete;

DROP SCHEMA IF EXISTS lab11;
CREATE SCHEMA lab11;
use lab11;

#================================ 1 ===============================
CREATE TABLE members (
    id          INT(5)        NOT NULL,
    userid      varchar(50)   NOT NULL,
    password    varchar(50)   NOT NULL,
    name        varchar(100)  NULL,
    tel         varchar(20)   NULL,
    age         INT           NULL,
    activated   varchar(1)    NULL,
    salary      INT           NULL,
    promotion   varchar(1)    NULL,
    PRIMARY KEY (id)
);

INSERT INTO members (id, userid, password, name, tel, age, activated, salary, promotion)
VALUES 
(1, 'Husky', '1234', 'Malee flower', '044-111222', 33, 'Y', 10000, NULL),
(2, 'Bean', 'zxcvb', 'Green bean', '044-222333', 12, 'N', 20000, NULL),
(3, 'Tana', '1234qaz', 'Tana Khon', '044-555888', 18, 'Y', 30000, NULL);
SELECT * FROM members;
#================================ 1 ===============================

DELIMITER $$
CREATE TRIGGER before_members_insert
BEFORE INSERT ON members
FOR EACH ROW
BEGIN
    IF NEW.age >= 18 THEN
        SET NEW.activated = 'Y';
    ELSE
        SET NEW.activated = 'N';
    END IF;
END $$
DELIMITER ;


INSERT INTO members (id, userid, password, name, tel, age, activated, salary, promotion)
VALUES (4, 'std1', '0987', 'May May', '044-214445', 25, NULL, 10000, NULL);
INSERT INTO members (id, userid, password, name, tel, age, activated, salary, promotion)
VALUES (5, 'std2', '5555', 'Jan May', '044-334445', 10, NULL, 15000, NULL);

SELECT * FROM members;

#============================= 2 ==================================


DELIMITER $$
CREATE TRIGGER before_members_update
BEFORE UPDATE ON members
FOR EACH ROW
BEGIN
    IF NEW.salary > OLD.salary THEN
        SET NEW.promotion = 'Y';
    ELSEIF  NEW.salary < OLD.salary THEN
        SET NEW.promotion = 'N';
    ELSE  
        SET NEW.promotion = 'A';
    END IF;
    
END $$
DELIMITER ;

UPDATE members SET salary = 20000 WHERE id = 1; #Y
SELECT * FROM members;
UPDATE members SET salary = 9000 WHERE id = 2; #if less N
SELECT * FROM members;
UPDATE members SET salary = 9000 WHERE id = 2; #if less N
SELECT * FROM members;

SELECT * FROM members WHERE id = 1;


#========================== 3 ===============================

CREATE TABLE membersArchives (
    id          INT(5),
    userid      varchar(50),
    password    varchar(50),
    name        varchar(100),
    tel         varchar(20),
    age         INT,
    activated   varchar(1),
    salary      INT,
    promotion   varchar(1),
    deleted_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

#===============================================================
DELIMITER $$
CREATE TRIGGER before_members_delete
BEFORE DELETE ON members
FOR EACH ROW
BEGIN
    INSERT INTO membersArchives (id, userid, password, name, tel, age, activated, salary, promotion)
    VALUES (OLD.id, OLD.userid, OLD.password, OLD.name, OLD.tel, OLD.age, OLD.activated, OLD.salary, OLD.promotion);
END $$
DELIMITER ;


DELETE FROM members WHERE id = 3;

SELECT * FROM members;

SELECT * FROM membersArchives;

