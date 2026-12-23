USE library_lab;

DROP PROCEDURE IF EXISTS e12_adjust_stock;

DELIMITER //

CREATE PROCEDURE e12_adjust_stock(
    IN p_book_id INT,
    IN p_change INT
)
BEGIN
    DECLARE v_stock INT;

    SELECT stock
    INTO v_stock
    FROM books
    WHERE book_id = p_book_id;

    IF v_stock IS NULL THEN
        SELECT 'Book not found!' AS Message;

    ELSEIF v_stock + p_change < 0 THEN
        SELECT 'Insufficient stock!' AS Message;

    ELSE
        UPDATE books
        SET stock = stock + p_change
        WHERE book_id = p_book_id;

        SELECT
            p_book_id AS Book_ID,
            v_stock AS Previous_Stock,
            v_stock + p_change AS New_Stock;
    END IF;
END //

DELIMITER ;
USE library_lab;

START TRANSACTION;

-- Test 1: Increase stock by 5
CALL e12_adjust_stock(1, 5);

-- Test 2: Try decreasing stock by 100
CALL e12_adjust_stock(2, -100);

-- Check temporary values
SELECT book_id, title, stock
FROM books
WHERE book_id IN (1, 2);

-- Restore original values
ROLLBACK;

-- Verify original values
SELECT book_id, title, stock
FROM books
WHERE book_id IN (1, 2);
USE library_lab;

SELECT
    COUNT(*) AS Total_Books,
    SUM(stock) AS Total_Stock,
    MIN(stock) AS Minimum_Stock,
    MAX(stock) AS Maximum_Stock
FROM books;
USE library_lab;

DROP PROCEDURE IF EXISTS e12_price_threshold;

DELIMITER //

CREATE PROCEDURE e12_price_threshold(IN p_threshold DECIMAL(8,2))
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_price DECIMAL(8,2);
    DECLARE v_below INT DEFAULT 0;
    DECLARE v_equal_or_above INT DEFAULT 0;

    DECLARE price_cursor CURSOR FOR
        SELECT price FROM books;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    OPEN price_cursor;

    price_loop: LOOP
        FETCH price_cursor INTO v_price;

        IF v_done = 1 THEN
            LEAVE price_loop;
        END IF;

        IF v_price < p_threshold THEN
            SET v_below = v_below + 1;
        ELSE
            SET v_equal_or_above = v_equal_or_above + 1;
        END IF;
    END LOOP;

    CLOSE price_cursor;

    SELECT
        p_threshold AS Price_Threshold,
        v_below AS Books_Below_Threshold,
        v_equal_or_above AS Books_At_Or_Above;
END //

DELIMITER ;
USE library_lab;

CALL e12_price_threshold(80.00);