#=========================
# แบบทดสอบ 8.1 — MySQL Views
#=========================
CREATE VIEW loan_view AS
SELECT branch_name, SUM(amount) AS 'SUM(amount)'
FROM loan
GROUP BY branch_name
HAVING SUM(amount) > 3000;

#=========================
#ข้อ 2: join_view (3 คะแนน)
#=========================
CREATE VIEW join_view AS
SELECT 
    a.account_number,
    a.branch_name,
    a.balance,
    c.customer_name
FROM account a
JOIN depositor d ON a.account_number = d.account_number
JOIN customer c  ON d.customer_name  = c.customer_name
WHERE a.branch_name = 'SUT';

#=========================
#ข้อ 3: account_view + WITH CHECK OPTION (2 คะแนน)
#=========================
CREATE VIEW account_view AS
SELECT *
FROM account
WHERE balance < 200
WITH CHECK OPTION;

#=========================
#ข้อ 4: ทดสอบ INSERT เข้า account_view (2 คะแนน)  balance น้อยกว่า 200 ครับ: ไม่ได้เพราะมัน มรี > 200
#=========================
# INSERT INTO account_view VALUES(4, 'SUT', 500);
INSERT INTO account_view VALUES(4, 'SUT', 150);

#=========================
#แบบทดสอบ 8.2 — MySQL Transactions
#=========================
DELIMITER $$

CREATE PROCEDURE transfer_money(
    IN amount_transfer FLOAT,
    IN from_acc_num    INT,
    IN to_acc_num      INT
)
BEGIN
    DECLARE errorStatus BOOLEAN DEFAULT FALSE;

    START TRANSACTION;
    BEGIN
        DECLARE EXIT HANDLER FOR NOT FOUND SET errorStatus = TRUE;

        UPDATE account
        SET balance = balance - amount_transfer
        WHERE account_number = from_acc_num;

        UPDATE account
        SET balance = balance + amount_transfer
        WHERE account_number = to_acc_num;
    END;

    IF errorStatus = TRUE THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END$$

DELIMITER ;
#ทกสอบ
#CALL test.transfer_money(10, 1, 3);

#=========================
#ข้อ 2: loan_money (5 คะแนน)
#=========================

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
    BEGIN
        DECLARE EXIT HANDLER FOR NOT FOUND SET errorStatus = TRUE;

        UPDATE account
        SET balance = balance - amount_transfer
        WHERE account_number = from_acc_num;

        UPDATE account
        SET balance = balance + amount_transfer
        WHERE account_number = to_acc_num;
    END;

    IF errorStatus = TRUE THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END$$

DELIMITER ;
CALL db_lab8.loan_money(103,'SUT',20000,'Som',1);
CALL db_lab8.loan_money(104,'SUT',20000,'Som',5);



