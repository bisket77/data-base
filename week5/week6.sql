select employee.FIRST_NAME,employee.LAST_NAME, department.name as department
from lab_week6.employee inner join lab_week6.department
ON employee.DEPT_ID = department.DEPT_ID
WHERE department.NAME = 'Operations';


select officer.FIRST_NAME,individual.FIRST_NAME 
From officer inner join individual -- ้าข้อมูลขวามือไม่ได้มันจะแสดง  Null
ON officer.CUST_ID = individual.CUST_ID;

select S.EMP_ID , S.FIRST_NAME , S.LAST_NAME , L.FIRST_NAME , L.LAST_NAME  
from employee as S LEFT join employee as L
ON S.SUPERIOR_EMP_ID= L.EMP_ID
LIMIT 5 ;

select officer.FIRST_NAME , officer.LAST_NAME 
from officer 
WHERE CUST_ID = (
SELECT CUST_ID from individual
where FIRST_NAME = "James" AND LAST_NAME = "Hadley");


select *  from account
where AVAIL_BALANCE  > (select avg(AVAIL_BALANCE) from account )
Order by OPEN_DATE ;

select EMP_ID, FIRST_NAME, FIRST_NAME, DEPT_ID from employee 
where DEPT_ID = (
	select DEPT_ID from	department
    Where DEPT_ID = 1
);













