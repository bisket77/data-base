-- ====================================================
-- 0) สร้าง Database
-- ====================================================
DROP DATABASE IF EXISTS db_lab8;
CREATE DATABASE db_lab8;
USE db_lab8;

-- ====================================================
-- 1) ตาราง
-- ====================================================
CREATE TABLE branch (
    branch_name CHAR(9)      NOT NULL,
    branch_city VARCHAR(20)  NOT NULL,
    asset       FLOAT        NULL,
    PRIMARY KEY (branch_name)
);

CREATE TABLE account (
    account_number INT     NOT NULL,
    branch_name    CHAR(9) NOT NULL,
    balance        FLOAT   NOT NULL,
    PRIMARY KEY (account_number),
    FOREIGN KEY (branch_name) REFERENCES branch(branch_name)
);

CREATE TABLE loan (
    loan_number INT     NOT NULL,
    branch_name CHAR(9) NOT NULL,
    amount      FLOAT   NOT NULL,
    PRIMARY KEY (loan_number),
    FOREIGN KEY (branch_name) REFERENCES branch(branch_name)
);

CREATE TABLE customer (
    customer_name   CHAR(9)     NOT NULL,
    customer_street VARCHAR(20) NOT NULL,
    customer_city   VARCHAR(20) NOT NULL,
    PRIMARY KEY (customer_name)
);

CREATE TABLE depositor (
    customer_name  CHAR(9) NOT NULL,
    account_number INT     NOT NULL,
    PRIMARY KEY (customer_name, account_number),
    FOREIGN KEY (customer_name)  REFERENCES customer(customer_name),
    FOREIGN KEY (account_number) REFERENCES account(account_number)
);

CREATE TABLE borrower (
    customer_name CHAR(9) NOT NULL,
    loan_number   INT     NOT NULL,
    PRIMARY KEY (customer_name, loan_number),
    FOREIGN KEY (customer_name) REFERENCES customer(customer_name),
    FOREIGN KEY (loan_number)   REFERENCES loan(loan_number)
);

-- ====================================================
-- 2) ข้อมูลเริ่มต้น
-- ====================================================
INSERT INTO branch VALUES ('SUT','Korat',2000000);
INSERT INTO branch VALUES ('Mall','Korat',1000000);

INSERT INTO account VALUES (1,'SUT',150);
INSERT INTO account VALUES (3,'Mall',200);

INSERT INTO loan VALUES (101,'SUT',2000);
INSERT INTO loan VALUES (102,'Mall',5000);

INSERT INTO customer VALUES ('Som','Mitr-Pab','Korat');
INSERT INTO customer VALUES ('Dang','Univ','Korat');

INSERT INTO depositor VALUES ('Som',1);
INSERT INTO depositor VALUES ('Dang',3);

INSERT INTO borrower VALUES ('Dang',101);
INSERT INTO borrower VALUES ('Dang',102);

-- ====================================================
-- 3) VIEW
-- ====================================================
CREATE VIEW loan_view AS
SELECT branch_name, SUM(amount) AS total_loan
FROM loan
GROUP BY branch_name
HAVING SUM(amount) > 3000;

CREATE VIEW join_view AS
SELECT a.account_number, a.branch_name, a.balance, c.customer_name
FROM account a
JOIN depositor d ON a.account_number = d.account_number
JOIN customer  c ON d.customer_name  = c.customer_name
WHERE a.branch_name = 'SUT';

CREATE VIEW account_view AS
SELECT * FROM account
WHERE balance < 200
WITH CHECK OPTION;

-- ====================================================
-- 4) STORED PROCEDURES
-- ====================================================
DELIMITER $$

-- 🔵 โอนเงิน
CREATE PROCEDURE transfer_money(
    IN amount_transfer FLOAT,
    IN from_acc_num    INT,
    IN to_acc_num      INT
)
BEGIN
    DECLARE errorStatus BOOLEAN DEFAULT FALSE;

    START TRANSACTION;

    -- หักเงิน (กันติดลบ)
    UPDATE account 
    SET balance = balance - amount_transfer 
    WHERE account_number = from_acc_num
      AND balance >= amount_transfer;

    IF ROW_COUNT() = 0 THEN
        SET errorStatus = TRUE;
    END IF;

    -- เพิ่มเงิน
    UPDATE account 
    SET balance = balance + amount_transfer 
    WHERE account_number = to_acc_num;

    IF ROW_COUNT() = 0 THEN
        SET errorStatus = TRUE;
    END IF;

    IF errorStatus THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END$$

-- 🟢 ยืมเงิน
CREATE PROCEDURE loan_money(
    IN loan_number   INT,
    IN b_name        CHAR(9),
    IN amount        FLOAT,
    IN customer_name CHAR(9),
    IN acc_number    INT
)
BEGIN
    DECLARE errorStatus BOOLEAN DEFAULT FALSE;

    START TRANSACTION;

    INSERT INTO loan VALUES(loan_number, b_name, amount);
    INSERT INTO borrower VALUES(customer_name, loan_number);

    UPDATE branch  
    SET asset = asset - amount 
    WHERE branch_name = b_name;

    IF ROW_COUNT() = 0 THEN
        SET errorStatus = TRUE;
    END IF;

    UPDATE account 
    SET balance = balance + amount 
    WHERE account_number = acc_number;

    IF ROW_COUNT() = 0 THEN
        SET errorStatus = TRUE;
    END IF;

    IF errorStatus THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END$$

DELIMITER ;

-- ====================================================
-- 5) TEST : VIEW
-- ====================================================
SELECT * FROM loan_view;
SELECT * FROM join_view;
INSERT INTO account_view VALUES (4,'SUT',150); -- ผ่าน
SELECT * FROM account_view;

-- ====================================================
-- 6) TEST : TRANSFER
-- ====================================================
SELECT account_number, balance FROM account;

CALL transfer_money(100,1,3);  -- ปกติ
SELECT * FROM account;

CALL transfer_money(100,3,1);  -- กลับ
SELECT * FROM account;

CALL transfer_money(10,1,8);   -- ❌ ไม่มีบัญชี → ROLLBACK
SELECT * FROM account;

CALL transfer_money(1000,1,3); -- ❌ เงินไม่พอ → ROLLBACK
SELECT * FROM account;

-- ====================================================
-- 7) TEST : LOAN
-- ====================================================
SELECT * FROM loan;
SELECT * FROM account;
SELECT * FROM branch;

CALL loan_money(105,'SUT',200000,'Som',1); -- ✔ ปกติ
SELECT * FROM account;
SELECT * FROM branch;

CALL loan_money(107,'SUT',200000,'Som',5); -- ❌ ไม่มีบัญชี → ROLLBACK
SELECT * FROM account;
SELECT * FROM branch;
SELECT * FROM loan;

SHOW TABLES;
CHECK TABLE `account (2)`;
DROP TABLE `account (2)`;
CHECK TABLE `account (2)`;
mysqldump -u root -p --single-transaction --skip-lock-tables mydb2 > dump.sql