CREATE DATABASE Library;
USE Library;

CREATE TABLE IF NOT EXISTS Books(
    Book_id INT AUTO_INCREMENT PRIMARY KEY,
    Title VARCHAR(100) NOT NULL,
    Author VARCHAR(100) NOT NULL,
    ISBN VARCHAR(20) UNIQUE,
    Publisher VARCHAR(100),
    Total_Copy INT NOT NULL,
    Available_Copy INT NOT NULL,
    CHECK (Total_Copy >= 0),
    CHECK (Available_Copy >= 0),
    CHECK (Available_Copy <= Total_Copy));

CREATE TABLE IF NOT EXISTS Users(
    User_id INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    CITY VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Contact_No VARCHAR(15),
    Registration_date DATE DEFAULT (CURRENT_DATE));

CREATE TABLE IF NOT EXISTS BOOKSINOUT (
    Transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    Book_id INT NOT NULL,
    User_id INT NOT NULL,
    Issue_date DATE NOT NULL,
    Due_date DATE NOT NULL,
    Return_date DATE DEFAULT NULL,
    STATUS ENUM('Issued', 'Returned') DEFAULT 'Returned',
    FOREIGN KEY (Book_id)
	REFERENCES Books(Book_id),
    FOREIGN KEY (User_id)
	REFERENCES Users(User_id),
    CHECK (Due_date >= Issue_date),
    CHECK (Return_date IS NULL OR Return_date >= Issue_date));

select * from books;
select * from users;
select * from BooksInOut;

INSERT INTO Books
(title, author, isbn, publisher, total_copy, available_copy)
VALUES
('Java Programming', 'James Gosling', '1001', 'Tech Books', 5, 5),
('Database Systems', 'Raghu Ramakrishnan', '1002', 'Pearson', 3, 3),
('Python Basics', 'John Smith', '1003', 'ABC Publications', 4, 4),
('Computer Networks', 'Andrew Tanenbaum', '1004', 'Pearson', 2, 2),
('C Programming', 'Balaurusamy Gosling', '1005', 'Tech Books', 5, 5),
('Operating Systems', 'Raghu Ramakrishnan', '1006', 'Pearson', 3, 3),
('Graphics', 'John Smith', '1007', 'ABC Publications', 4, 4),
('Computer Networks', 'Andrew Tanenbaum', '1008', 'Pearson', 2, 2);
select * from books;

select * from users;
INSERT INTO Users
(Name,City,Email,Contact_No)
VALUES
('Aarah','Nagercoil', 'aarah@gmail.com', '9876543210'),
('Anushiya','Kanyakumari', 'anushiya95@gmail.com', '8906543671'),
('Ruban','Nagercoil', 'Ruban@gmail.com', '7776543210'),
('Daffine','Kanyakumari', 'Daffine@gmail.com', '9906543671'),
('Louis','Kanyakumari', 'Louis@gmail.com', '6876543210'),
('Monica','Kanyakumari', 'Monica@gmail.com', '7306543671'),
('Sharmila','Nagercoil', 'Sharmila@gmail.com', '9878043210'),
('Yougin','Nagercoil', 'Yougin@gmail.com', '8006543671');

select * from books;
select * from users;
select * from BooksInOut;

DELIMITER //
CREATE PROCEDURE P_IssueBook(
    IN p_book_id INT,
    IN p_user_id INT
)
BEGIN
    DECLARE v_available INT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT available_copy
    INTO v_available
    FROM Books 
    WHERE book_id = p_book_id
    FOR UPDATE;

    IF (v_available IS NULL) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book not found';
    END IF;

    IF v_available <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book currently not available';
    END IF;

    UPDATE Books
    SET available_copy = available_copy - 1
    WHERE book_id = p_book_id;

    INSERT INTO BooksInOUT 
    (book_id, user_id, issue_date, due_date, status) 
    VALUES
    (p_book_id, p_user_id, CURRENT_DATE,
     DATE_ADD(CURRENT_DATE, INTERVAL 30 DAY),
     'Issued');

    COMMIT;
END //

DELIMITER ;

select * from users;
select * from books;
select * from booksInOUT



DELIMITER //
CREATE PROCEDURE P_ReturnBook(
    IN p_transaction_id INT
)
BEGIN
    DECLARE v_book_id INT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT book_id
    INTO v_book_id
    FROM BooksInOut 
    WHERE transaction_id = p_transaction_id
      AND status = 'Issued'
    FOR UPDATE;

    IF (v_book_id IS NULL) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid transaction or book already returned';
    END IF;

    UPDATE BooksInOUT
    SET status = 'Returned',
        return_date = CURRENT_DATE
    WHERE transaction_id = p_transaction_id;

    UPDATE Books
    SET available_copy = available_copy + 1
    WHERE book_id = v_book_id;

    COMMIT;
END //

DELIMITER ;


call p_issuebook(6,5);
call p_returnbook(5);

select * from books;
select * from BooksInOUT;

SELECT
    T.transaction_id,
    U.name,
    B.title,
    T.issue_date,
    T.due_date,
    T.status
FROM BooksInOut T
JOIN Users U ON T.user_id = U.user_id
JOIN Books B ON T.book_id = B.book_id
WHERE T.status = 'Issued';

SELECT
    T.transaction_id,
    U.name,
    B.title,
    T.issue_date,
    T.due_date,
    T.status
FROM BooksInOut T
JOIN Users U ON T.user_id = U.user_id
JOIN Books B ON T.book_id = B.book_id
WHERE T.status = 'Returned';

SELECT
    T.transaction_id,
    U.name,
    B.title,
    T.issue_date,
    T.due_date,
    T.return_date,
    T.status
FROM BooksInOut T
JOIN Users U ON T.user_id = U.user_id
JOIN Books B ON T.book_id = B.book_id
ORDER BY T.transaction_id;
