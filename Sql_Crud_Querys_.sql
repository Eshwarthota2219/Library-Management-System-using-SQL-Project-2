--Libary Management System Project 2

-- PROJECT TASKS
-- CRUD Operations
--Create: Inserted sample records into the books table.
--Read: Retrieved and displayed data from various tables.
--Update: Updated records in the employees table.
--Delete: Removed records from the members table as needed

--Task 1. Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"
INSERT  into books values('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')
select * from books;

-- Task 2: Update an Existing Member's Address
select * from members
UPDATE members 
SET member_adress ='124 Main Ts'
WHERE member_id='C101'

-- Task 3: Delete a Record from the Issued Status Table -- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.
DELETE issued_status
WHERE issued_id='IS121'
select * from issued_status

--Task 4: Retrieve All Books Issued by a Specific Employee -- Objective: Select all books issued by the employee with emp_id = 'E101'.
SELECT * FROM issued_status
WHERE issued_emp_id = 'E101'

--Task 5: List Members Who Have Issued More Than One Book -- Objective: Use GROUP BY to find members who have issued more than one book.
select * from issued_status;

select issued_emp_id,count(*) as books_issued
from issued_status
group by issued_emp_id
having count(*)>1

--  CTAS (Create Table As Select)
--Task 6: Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**
SELECT 
    b.isbn,
    ist.issued_book_name,
    COUNT(ist.issued_id) AS issued_books
INTO books_issued_counts   -- creates the new table
FROM books b
RIGHT JOIN issued_status AS ist
    ON ist.issued_book_isbn = b.isbn
GROUP BY b.isbn, ist.issued_book_name;

select * from books_issued_counts


--Data Analysis & Findings
--The following SQL queries were used to address specific questions:
--Task 7. Retrieve All Books in a Specific Category:
select * from books
WHERE  category ='Classic'

--Task 8: Find Total Rental Income by Category:(using join because if records are repated it will calculate wrong)
SELECT 
    b.category,
    SUM(b.rental_price),
    COUNT(*) as count_book
FROM 
issued_status as ist
JOIN
books as b
ON b.isbn = ist.issued_book_isbn
GROUP BY b.category

--TASK 9 List Members Who Registered in the Last 180 Days:
SELECT *
FROM members
WHERE reg_date >= DATEADD(DAY, -180, GETDATE());

-- TASK 10 List Employees with Their Branch Manager's Name and their branch details:
SELECT 
    e1.emp_id,
    e1.emp_name,
    e1.position,
    e1.salary,
    b.*,
    e2.emp_name as manager
FROM empolyess as e1
JOIN 
branch as b
ON e1.branch_id = b.branch_id    
JOIN
empolyess e2
ON e2.emp_id = b.manager_id

-- Task 11. Create a Table of Books with Rental Price Above a Certain Threshold:

select * 
into Threshold_table
from books
where rental_price>=7;

select * from Threshold_table

--Task 12: Retrieve the List of Books Not Yet Returned

select rs.issued_id,b.issued_book_name
from issued_status b
left join return_status rs
on b.issued_id=rs.issued_id
where return_id is null;

