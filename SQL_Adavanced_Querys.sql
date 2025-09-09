--Advanced SQL Operations
--Task 13: Identify Members with Overdue Books
--Write a query to identify members who have overdue books (assume a 30-day return period).
--Display the member's_id, member's name, book title, issue date, and days overdue.

--issued_status=members=books=return_status
-- filter books which is return
--overdue >30

select s.issued_member_id,
       m.member_name,
       bk.book_tittle,
       s.issued_date,
       rs.return_date,
    DATEDIFF(day,s.issued_date,GETDATE())  as overdue_books

from issued_status s
inner join members m
on s.issued_member_id=m.member_id
join 
books bk
on bk.isbn=s.issued_book_isbn
left join 
return_status rs
on rs.issued_id=s.issued_id
where rs.return_date is null
and DATEDIFF(day,s.issued_date,GETDATE())>30
order by overdue_books ASC


--Task 14: Update Book Status on Return
--Write a query to update the status of books in the books table to "Yes" when they are returned (based on entries in the return_status table).
select bk.book_tittle,
       ss.issued_date,
       rs.return_date
from books bk 
inner join 
issued_status ss
on bk.isbn=ss.issued_book_isbn
inner join 
return_status rs
on ss.issued_id=rs.issued_id

--STROE PROCENDURE

CREATE OR REPLACE PROCEDURE add_return_records(p_return_id VARCHAR(10), p_issued_id VARCHAR(10), p_book_quality VARCHAR(10))
LANGUAGE plpgsql
AS $$

DECLARE
    v_isbn VARCHAR(50);
    v_book_name VARCHAR(80);
    
BEGIN
    -- all your logic and code
    -- inserting into returns based on users input
    INSERT INTO return_status(return_id, issued_id, return_date, book_quality)
    VALUES
    (p_return_id, p_issued_id, CURRENT_DATE, p_book_quality);

    SELECT 
        issued_book_isbn,
        issued_book_name
        INTO
        v_isbn,
        v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id;

    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;

    RAISE NOTICE 'Thank you for returning the book: %', v_book_name;
    
END;
$$


-- Testing FUNCTION add_return_records

issued_id = IS135
ISBN = WHERE isbn = '978-0-307-58837-1'

SELECT * FROM books
WHERE isbn = '978-0-307-58837-1';

SELECT * FROM issued_status
WHERE issued_book_isbn = '978-0-307-58837-1';

SELECT * FROM return_status
WHERE issued_id = 'IS135';

-- calling function 
CALL add_return_records('RS138', 'IS135', 'Good');

-- calling function 
CALL add_return_records('RS148', 'IS140', 'Good');

--Task 15: Branch Performance Report
--Create a query that generates a performance report for each branch, showing the number of books issued, 
--the number of books returned, and the total revenue generated from book rentals.

select 
      b.branch_id,
      b.branch_adress,
      count(ist.issued_id) as numner_of_books_issued,
      count(rs.return_id) as number_book_returned,
      sum(bk.rental_price) as total_revenue
into branch_reports
from issued_status as ist
join
empolyess as e
on e.emp_id=ist.issued_emp_id
join 
branch as b
on e.branch_id=b.branch_id
left join
return_status as rs
on rs.issued_id=ist.issued_id
join 
books as bk
on ist.issued_book_isbn=bk.isbn
group by b.branch_id, b.branch_adress

select * from branch_reports

--Task 16: CTAS: Create a Table of Active Members
--Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book in the last 2 months.

SELECT *
INTO active_members
FROM members
WHERE member_id IN (
    SELECT DISTINCT issued_member_id
    FROM issued_status
    WHERE issued_date >= DATEADD(MONTH, -2, GETDATE())
);

-- Check results
SELECT * FROM active_members;

--Task 17: Find Employees with the Most Book Issues Processed
-- Write a query to find the top 3 employees who have processed the most book issues. 
--Display the employee name, number of books processed, and their branch.

SELECT TOP 3 e.emp_name,COUNT(ss.issued_id) as number_of_books_processed,b.branch_adress
FROM branch as  b
INNER JOIN
empolyess as  e
on b.branch_id=e.branch_id
INNER JOIN
issued_status as  ss
on e.emp_id=ss.issued_emp_id
GROUP BY e.emp_name,b.branch_adress
ORDER BY number_of_books_processed desc

--Task 18: Identify Members Issuing High-Risk Books
--Write a query to identify members who have issued books more than twice with the status "yes" in the books table. 
--Display the member name, book title, and the number of times they've issued  books.

SELECT 
    m.member_name,
    bk.status,
    COUNT(ist.issued_emp_id) AS issued_books
FROM members AS m
INNER JOIN issued_status AS ist
    ON m.member_id = ist.issued_member_id
INNER JOIN books AS bk
    ON ist.issued_book_isbn = bk.isbn
GROUP BY m.member_name, bk.status
HAVING COUNT(ist.issued_emp_id) > 2;

select * from books

--Task 19: Stored Procedure Objective: Create a stored procedure to manage the status of books in a library system. Description: --
--Write a stored procedure that updates the status of a book in the library based on its issuance. The procedure should function as follows: 
--The stored procedure should take the book_id as an input parameter. The procedure should first check if the book is available (status = 'yes'). 
--If the book is available, it should be issued, and the status in the books table should be updated to 'no'. 
--If the book is not available (status = 'no'), the procedure should return an error message indicating that the book is currently not available.


CREATE OR ALTER PROCEDURE issue_book
    @p_issued_id VARCHAR(10),
    @p_issued_member_id VARCHAR(30),
    @p_issued_book_isbn VARCHAR(30),
    @p_issued_emp_id VARCHAR(30)
AS
BEGIN
    DECLARE @v_status VARCHAR(10);

    -- Check if the book is available
    SELECT @v_status = status
    FROM books
    WHERE isbn = @p_issued_book_isbn;

    IF @v_status = 'yes'
    BEGIN
        -- Insert into issued_status
        INSERT INTO issued_status(issued_id, issued_member_id, issued_date, issued_book_isbn, issued_emp_id)
        VALUES (@p_issued_id, @p_issued_member_id, CAST(GETDATE() AS DATE), @p_issued_book_isbn, @p_issued_emp_id);

        -- Update books table
        UPDATE books
        SET status = 'no'
        WHERE isbn = @p_issued_book_isbn;

        PRINT 'Book record successfully inserted for ISBN: ' + @p_issued_book_isbn;
    END
    ELSE
    BEGIN
        PRINT 'Sorry, the book you requested is not available. ISBN: ' + @p_issued_book_isbn;
    END
END;
EXEC issue_book 'IS155', 'C108', '978-0-553-29698-2', 'E104';
EXEC issue_book 'IS156', 'C108', '978-0-375-41398-8', 'E104';

SELECT * FROM books WHERE isbn = '978-0-375-41398-8';
SELECT * FROM issued_status;



--Task 20: Create Table As Select (CTAS) Objective: 
--Create a CTAS (Create Table As Select) query to identify overdue books and calculate fines.
--Description: Write a CTAS query to create a new table that lists each member and the books they have issued but not returned within 30 days. 
--The table should include: The number of overdue books. The total fines, with each day's fine calculated at $0.50. The number of books issued by each member. 
--The resulting table should show: Member ID Number of overdue books Total fines
-- Create a new table for overdue fines
-- Create table overdue_fines with per-member overdue info
SELECT 
    m.member_id,
    m.member_name,
    COUNT(ist.issued_id) AS overdue_books,
    SUM(0.5 * (DATEDIFF(DAY, ist.issued_date, GETDATE()) - 30)) AS total_fines,
    COUNT(*) AS total_books_issued
INTO overdue_fines
FROM members AS m
INNER JOIN issued_status AS ist
    ON m.member_id = ist.issued_member_id
LEFT JOIN return_status AS rs
    ON ist.issued_id = rs.issued_id
WHERE rs.return_date IS NULL
  AND DATEDIFF(DAY, ist.issued_date, GETDATE()) > 30
GROUP BY m.member_id, m.member_name;

select * from overdue_fines


