
DROP DATABASE IF EXISTS db_lab8;
CREATE DATABASE db_lab8;
USE db_lab8;

-- สร้างตาราง
CREATE TABLE branch (
    branch_name CHAR(9)      NOT NULL,
    branch_city VARCHAR(20)  NOT NULL,
    asset       FLOAT        NULL,
    CONSTRAINT branch_pk PRIMARY KEY (branch_name)
);

CREATE TABLE account (
    account_number INT     NOT NULL,
    branch_name    CHAR(9) NOT NULL,
    balance        FLOAT   NOT NULL,
    CONSTRAINT account_pk PRIMARY KEY (account_number),
    CONSTRAINT account_fk FOREIGN KEY (branch_name) REFERENCES branch(branch_name)
);

CREATE TABLE loan (
    loan_number INT     NOT NULL,
    branch_name CHAR(9) NOT NULL,
    amount      FLOAT   NOT NULL,
    CONSTRAINT loan_pk PRIMARY KEY (loan_number),
    CONSTRAINT loan_fk FOREIGN KEY (branch_name) REFERENCES branch(branch_name)
);

CREATE TABLE customer (
    customer_name   CHAR(9)     NOT NULL,
    customer_street VARCHAR(20) NOT NULL,
    customer_city   VARCHAR(20) NOT NULL,
    CONSTRAINT customer_pk PRIMARY KEY (customer_name)
);

CREATE TABLE depositor (
    customer_name  CHAR(9) NOT NULL,
    account_number INT     NOT NULL,
    CONSTRAINT depositor_pk PRIMARY KEY (customer_name, account_number),
    CONSTRAINT depositor_fk1 FOREIGN KEY (customer_name)  REFERENCES customer(customer_name),
    CONSTRAINT depositor_fk2 FOREIGN KEY (account_number) REFERENCES account(account_number)
);

CREATE TABLE borrower (
    customer_name CHAR(9) NOT NULL,
    loan_number   INT     NOT NULL,
    CONSTRAINT borrower_pk PRIMARY KEY (customer_name, loan_number),
    CONSTRAINT borrower_fk1 FOREIGN KEY (customer_name) REFERENCES customer(customer_name),
    CONSTRAINT borrower_fk2 FOREIGN KEY (loan_number)   REFERENCES loan(loan_number)
);

-- ====================================================
-- Insert ข้อมูล
-- ====================================================
INSERT INTO branch   VALUES ('SUT',  'Korat', 2000000);
INSERT INTO branch   VALUES ('Mall', 'Korat', 1000000);

INSERT INTO account  VALUES (1, 'SUT',  150);
INSERT INTO account  VALUES (3, 'Mall', 200);

INSERT INTO loan     VALUES (101, 'SUT',  2000);
INSERT INTO loan     VALUES (102, 'Mall', 5000);

INSERT INTO customer VALUES ('Som',  'Mitr-Pab', 'Korat');
INSERT INTO customer VALUES ('Dang', 'Univ',     'Korat');

INSERT INTO depositor VALUES ('Som',  1);
INSERT INTO depositor VALUES ('Dang', 3);

INSERT INTO borrower VALUES ('Dang', 101);
INSERT INTO borrower VALUES ('Dang', 102);

-- ====================================================
-- 8.1 : loan_view
-- ====================================================

CREATE VIEW loan_view AS
SELECT branch_name, SUM(amount) AS 'SUM(amount)'
FROM loan
GROUP BY branch_name
HAVING SUM(amount) > 3000;

SELECT * FROM loan_view;

-- ====================================================
-- 8.1 ข้อ 2: join_view
-- ====================================================
CREATE VIEW join_view AS
SELECT a.account_number, a.branch_name, a.balance, c.customer_name
FROM account a
JOIN depositor d ON a.account_number = d.account_number
JOIN customer  c ON d.customer_name  = c.customer_name
WHERE a.branch_name = 'SUT';

SELECT * FROM join_view;

-- ====================================================
-- 8.1 ข้อ 3: account_view
-- ====================================================
CREATE VIEW account_view AS 
SELECT * FROM account
WHERE balance < 200
WITH CHECK OPTION;

SELECT * FROM account_view;
SELECT * FROM loan_view;
-- ====================================================
-- 8.1 ข้อ 4: ทดสอบ INSERT 
#INSERT INTO account_view VALUES(4, 'SUT', 500);

INSERT INTO account_view VALUES(5, 'SUT', 150);
SELECT * FROM account_view;


-- ====================================================
-- 8.2 Stored Procedures
-- ====================================================
DROP PROCEDURE IF EXISTS transfer_money;
DELIMITER $$

CREATE PROCEDURE transfer_money(
    IN amount_transfer FLOAT,
    IN from_acc_num    INT,
    IN to_acc_num      INT
)
BEGIN
    DECLARE errorStatus BOOLEAN DEFAULT FALSE;

    START TRANSACTION;

    -- หักเงิน (ต้องมีเงินพอ)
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
        SELECT account_number, balance FROM account;
        #SELECT 'TRANSFER FAIL (rollback)' AS status;
    ELSE
        COMMIT;
        #SELECT 'TRANSFER SUCCESS' AS status;
        SELECT account_number, balance FROM account;
    END IF;

END$$
DELIMITER ;


-- ทดสอบ  โอน
-- ====================================================
SELECT account_number, balance FROM account;

CALL transfer_money(100, 1, 3);   
CALL transfer_money(100, 3, 1);   
SELECT account_number, balance FROM account;

CALL transfer_money(10, 1, 8);  #ROLLBACK
CALL transfer_money(10, 8, 1);   


#===================================================
DROP PROCEDURE IF EXISTS loan_money;
DELIMITER $$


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
    -- เพิ่ม loan
    INSERT INTO loan VALUES(loan_number, b_name, amount);
    -- เพิ่ม borrower
    INSERT INTO borrower VALUES(customer_name, loan_number);

    -- หักเงิน branch
   UPDATE branch  
	SET asset = asset - amount 
	WHERE branch_name = b_name
	AND asset >= amount;

    IF ROW_COUNT() = 0 THEN
        SET errorStatus = TRUE;
    END IF;

    -- เติมเงินบัญชี
    UPDATE account 
    SET balance = balance + amount 
    WHERE account_number = acc_number;

    IF ROW_COUNT() = 0 THEN
        SET errorStatus = TRUE;
         SELECT 'เงินใน branch ไม่พอ' AS error_msg;
    END IF;

    IF errorStatus THEN
        ROLLBACK;
       # SELECT 'LOAN FAIL (rollback)' AS status;
		SELECT * FROM loan;
		SELECT * FROM account;
		select * FROM borrower;
		SELECT branch_name, asset FROM branch;
    ELSE
        COMMIT;
        #SELECT 'LOAN SUCCESS' AS status;
        SELECT * FROM loan;
		SELECT * FROM account;
		select * FROM borrower;
		SELECT branch_name, asset FROM branch;
    END IF;

END$$
DELIMITER ;

-- ทดสอบ loan_money
# --------------ลบก่อน
DELETE FROM borrower WHERE loan_number IN (103, 104);
DELETE FROM loan WHERE loan_number IN (103, 104);

SELECT * FROM loan;
select * FROM borrower;
SELECT branch_name, asset FROM branch;
SELECT account_number, balance FROM account;

SELECT * FROM loan;
SELECT * FROM account;
SELECT * FROM branch;

CALL loan_money(210,'SUT',200000,'Som',1);  -- success
SELECT * FROM loan;
SELECT * FROM account;
select * FROM borrower;
SELECT branch_name, asset FROM branch;

CALL loan_money(21,'SUT',200000000000,'Som',1);  -- > amount
SELECT * FROM loan;
SELECT * FROM account;
SELECT branch_name, asset FROM branch;

CALL loan_money(201,'SUT',50000,'Som',999); -- ❌ ไม่มีบัญชี
SELECT * FROM loan;
SELECT * FROM account;
SELECT * FROM branch;