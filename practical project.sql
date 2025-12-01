DROP DATABASE smart_library;

CREATE DATABASE smart_library;
USE smart_library;

-- 1. Authors Table
CREATE TABLE Authors (
    author_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE
);


DROP TABLE IF EXISTS Books;

CREATE TABLE Books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(150),
    author_id INT,
    category VARCHAR(50),
    isbn VARCHAR(20),
    published_date DATE,
    price DECIMAL(10,2),
    available_copies INT,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id)
);

DROP TABLE IF EXISTS Members;

CREATE TABLE Members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    email VARCHAR(100),
    phone_number VARCHAR(15),
    membership_date DATE
);


-- 4. Transactions Table
CREATE TABLE Transactions (
    transaction_id INT PRIMARY KEY,
    member_id INT,
    book_id INT,
    borrow_date DATE,
    return_date DATE,
    fine_amount DECIMAL(10,2),
    FOREIGN KEY (member_id) REFERENCES Members(member_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id)
);

INSERT INTO Authors (name, email) VALUES
('Rohan Mehta', 'rohan.mehta@gmail.com'),
('Sanya Kapoor', 'sanya.kapoor@gmail.com'),
('Arjun Malhotra', 'arjun.malhotra@gmail.com');



INSERT INTO Books (title, author_id, category, isbn, published_date, price, available_copies)
VALUES
('The Secret Library', 3, 'Fantasy', 'HP123', '2010-05-05', 900, 5),
('Science of Success', 2, 'Science', 'WF777', '2000-01-01', 500, 3),
('Love Beyond Words', 1, 'Romance', 'HG567', '2014-06-18', 350, 2),
('Shadow Code', 3, 'Thriller', 'DF321', '2016-02-10', 750, 4);



INSERT INTO Members (name, email, phone_number, membership_date)
VALUES
('Deep', 'deep@gmail.com', '9999999999', '2021-05-01'),
('Jay', 'jay@gmail.com', '8888888888', '2023-01-11'),
('Smit', 'smit@gmail.com', '7777777777', '2019-03-15');


INSERT INTO Transactions VALUES
(1001,1,101,'2023-01-05','2023-01-15',0),
(1002,1,103,'2023-02-10','2023-02-28',20),
(1003,2,102,'2024-03-01',NULL,0),
(1004,3,105,'2022-11-15','2022-11-20',0);

INSERT INTO Books VALUES (106,'India 2020',1,'Science','ISBN006','2012-01-01',400,6);

UPDATE Books
SET available_copies = available_copies - 1
WHERE book_id = 102;

DELETE FROM Members
WHERE member_id NOT IN (
    SELECT DISTINCT member_id
    FROM Transactions
    WHERE borrow_date >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
);

SELECT * FROM Books
WHERE available_copies > 0;

SELECT * FROM Books
WHERE published_date > '2015-01-01';

SELECT * FROM Books
ORDER BY price DESC
LIMIT 5;

SELECT * FROM Members
WHERE membership_date < '2022-01-01';

SELECT * FROM Books
WHERE category='Science' AND price < 500;

SELECT * FROM Books
WHERE available_copies = 0;

SELECT M.*
FROM Members M
LEFT JOIN Transactions T ON M.member_id=T.member_id
GROUP BY M.member_id
HAVING membership_date > '2020-01-01' OR COUNT(T.transaction_id) > 3;

SELECT * FROM Books ORDER BY title ASC;

SELECT member_id, COUNT(*) AS total_borrowed
FROM Transactions
GROUP BY member_id;

SELECT category, COUNT(*) AS total_books
FROM Books
GROUP BY category;

SELECT category, COUNT(*) FROM Books GROUP BY category;

SELECT AVG(price) AS average_price FROM Books;

SELECT book_id, COUNT(*) AS times_borrowed
FROM Transactions
GROUP BY book_id
ORDER BY times_borrowed DESC
LIMIT 1;

SELECT SUM(fine_amount) AS total_fines FROM Transactions;

SELECT B.title, A.name
FROM Books B
INNER JOIN Authors A ON B.author_id=A.author_id;

SELECT M.name, T.book_id
FROM Members M
LEFT JOIN Transactions T ON M.member_id=T.member_id;

SELECT B.*
FROM Transactions T
RIGHT JOIN Books B ON T.book_id=B.book_id
WHERE T.book_id IS NULL;

SELECT M.*
FROM Members M
LEFT JOIN Transactions T ON M.member_id=T.member_id
WHERE T.member_id IS NULL;

SELECT *
FROM Books
WHERE book_id IN (
    SELECT book_id FROM Transactions
    WHERE member_id IN (
        SELECT member_id FROM Members
        WHERE membership_date > '2022-01-01'
    )
);

SELECT * FROM Books
WHERE book_id = (
    SELECT book_id 
    FROM Transactions
    GROUP BY book_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

SELECT * FROM Members
WHERE member_id NOT IN (SELECT DISTINCT member_id FROM Transactions);

SELECT YEAR(published_date) AS publish_year, COUNT(*)
FROM Books
GROUP BY YEAR(published_date);

SELECT transaction_id,
DATEDIFF(return_date, borrow_date) AS days_diff
FROM Transactions;

SELECT DATE_FORMAT(borrow_date,'%d-%m-%Y') AS formatted_date
FROM Transactions;

SELECT UPPER(title) FROM Books;

SELECT TRIM(name) FROM Authors;

SELECT IFNULL(email, 'Not Provided') FROM Members;

SELECT book_id,
       COUNT(*) AS borrow_count,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS ranking
FROM Transactions
GROUP BY book_id;

SELECT member_id,
       COUNT(*) OVER (PARTITION BY member_id ORDER BY borrow_date) AS cumulative_borrowed
FROM Transactions;

SELECT member_id, borrow_date,
       COUNT(*) OVER (PARTITION BY member_id ORDER BY borrow_date 
       ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg
FROM Transactions;

SELECT member_id, name,
CASE
    WHEN member_id IN (
        SELECT member_id FROM Transactions
        WHERE borrow_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
    ) THEN 'Active'
    ELSE 'Inactive'
END AS Membership_Status
FROM Members;

SELECT title,
CASE
    WHEN published_date > '2020-01-01' THEN 'New Arrival'
    WHEN published_date < '2000-01-01' THEN 'Classic'
    ELSE 'Regular'
END AS Category_Type
FROM Books;