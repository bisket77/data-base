#1.1 ----------------------------------------------
DELIMITER //
DROP PROCEDURE IF EXISTS getAccountCustomer //
CREATE PROCEDURE getAccountCustomer()
BEGIN
    SELECT *
    FROM tablebank.account a
    INNER JOIN tablebank.depositor d
        ON a.account_number = d.account_number
    INNER JOIN tablebank.customer c
        ON d.customer_name = c.customer_name
    ORDER BY a.account_number ASC;
END //

DELIMITER ;
CALL tablebank.getAccountCustomer();

#1.2 ----------------------------------------------
delimiter //
create procedure getTotalAsset()
begin
	select sum(asset) as totalAsset from branch;
end //

delimiter ;
call getTotalAsset();

#1.3 ----------------------------------------------
DELIMITER //
DROP PROCEDURE IF EXISTS getAssetAvgBalance //
CREATE PROCEDURE getAssetAvgBalance(
    IN b_name VARCHAR(20),
    OUT b_asset FLOAT,
    OUT avg_a_balance FLOAT
)
BEGIN
    -- asset ของ branch
    SELECT asset
    INTO b_asset
    FROM tablebank.branch
    WHERE branch_name = b_name;
    -- average balance
    SELECT AVG(balance)
    INTO avg_a_balance
    FROM tablebank.account
    WHERE branch_name = b_name;
END //

DELIMITER ;
CALL tablebank.getAssetAvgBalance('Mall', @b_asset, @avg_a_balance);
SELECT @b_asset, @avg_a_balance;

#1.4 ----------------------------------------------
DELIMITER //
DROP PROCEDURE IF EXISTS checkAccountStatus //
CREATE PROCEDURE checkAccountStatus(
    IN a_number INT,
    OUT a_status VARCHAR(20)
)
BEGIN
    DECLARE a_balance FLOAT;
    DECLARE l_amount FLOAT;
    -- ดึง balance
    SELECT balance 
    INTO a_balance
    FROM tablebank.account
    WHERE account_number = a_number;
    -- ดึง loan รวมของลูกค้า (ผ่าน borrower)
    SELECT IFNULL(SUM(l.amount), 0)
    INTO l_amount
    FROM tablebank.borrower b
    JOIN tablebank.loan l 
        ON b.loan_number = l.loan_number
    JOIN tablebank.depositor d 
        ON b.customer_name = d.customer_name
    WHERE d.account_number = a_number;
    -- เปรียบเทียบ
    IF a_balance > l_amount THEN
        SET a_status = 'OK';
    ELSEIF a_balance = l_amount THEN
        SET a_status = 'Warning';
    ELSE
        SET a_status = 'Critical';
    END IF;
END //

DELIMITER ;
set @a_number = 3;
call checkAccountStatus(@a_number , @a_status);
select @a_number , @a_status;

#1.5 ----------------------------------------------
delete from
delimiter //
create procedure InsertAccountCustomer(
    in a_number int ,
    in b_name varchar(20) ,
    in a_balance float ,
    in d_cname varchar(50) ,
    in c_street varchar(50) ,
    in c_city varchar(50))
begin
	declare EXIT HANDLER FOR 1062
    
    select concat('Duplicate key (', a_number ,') occured') as message;
	insert into account values (a_number , b_name , a_balance);
    insert into depositor values (d_cname , a_number);
    insert into customer values (d_cname , c_street , c_city);
end //


delimiter ;
call InsertAccountCustomer(3,'SUT',300,'Nun','University','Korat');

#2.1 ----------------------------------------------
delimiter //
create function GenAccountNumber(
	a_number int
) returns varchar(20) CHARSET utf8 deterministic
begin
    return (a_number + 100);
end //

delimiter ;
insert into account values (GenAccountNumber(4) , 'SUT' , 3000);
select * from account;

#2.2 ----------------------------------------------
delimiter //
create function BranchNameToID(
	b_name varchar(20)
) returns varchar(20) charset utf8 deterministic
begin 
	declare name_to_id char(4);
    
    if (b_name = 'SUT') then
		set name_to_id = '0001';
	elseif (b_name = 'Mall') then
		set name_to_id = '0002';
	end if ;
    return (name_to_id);
end //

delimiter ;
select BranchNameToID(branch.branch_name) as BranchNameToID , branch.*
from branch
order by BranchNameToID;
