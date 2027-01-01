USE LittleLemonDB;

DROP PROCEDURE IF EXISTS CancelOrder;

DELIMITER $$

CREATE PROCEDURE CancelOrder(IN p_OrderID INT)
BEGIN
    DECLARE v_OrderExists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_OrderExists
    FROM orders
    WHERE OrderID = p_OrderID
    FOR UPDATE;

    IF v_OrderExists = 0 THEN

        ROLLBACK;

        SELECT CONCAT(
            'Order ', p_OrderID, ' does not exist'
        ) AS Confirmation;

    ELSE

        DELETE FROM orderdeliverystatus
        WHERE OrderID = p_OrderID;

        DELETE FROM orderitems
        WHERE OrderID = p_OrderID;

        DELETE FROM orders
        WHERE OrderID = p_OrderID;

        COMMIT;

        SELECT CONCAT(
            'Order ', p_OrderID, ' is cancelled'
        ) AS Confirmation;

    END IF;

END $$

DELIMITER ;

-- Test nonexistent order

CALL CancelOrder(999);

-- Create a temporary test order

START TRANSACTION;

INSERT INTO orders
    (OrderDate, TotalCost, CustomerID, StaffID, BookingID)
VALUES
    (CURRENT_DATE(), 45.00, 1, 2, NULL);

SET @test_order_id = LAST_INSERT_ID();

INSERT INTO orderitems
    (OrderID, MenuItemID, Quantity, UnitPrice)
VALUES
    (@test_order_id, 2, 1, 45.00);

INSERT INTO orderdeliverystatus
    (OrderID, DeliveryDate, Status)
VALUES
    (@test_order_id, NULL, 'Pending');

COMMIT;

SELECT @test_order_id AS TestOrderID;

--  Verify test order before cancellation

SELECT * FROM orders
WHERE OrderID = @test_order_id;

SELECT * FROM orderitems
WHERE OrderID = @test_order_id;

SELECT * FROM orderdeliverystatus
WHERE OrderID = @test_order_id;

-- Cancel test order

CALL CancelOrder(@test_order_id);

-- Verify cancellation

SELECT 'orders' AS TableName, COUNT(*) AS Records
FROM orders
WHERE OrderID = @test_order_id

UNION ALL

SELECT 'orderitems', COUNT(*)
FROM orderitems
WHERE OrderID = @test_order_id

UNION ALL

SELECT 'orderdeliverystatus', COUNT(*)
FROM orderdeliverystatus
WHERE OrderID = @test_order_id;

-- Verify stored procedures

SELECT
    ROUTINE_NAME,
    ROUTINE_TYPE
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
AND ROUTINE_TYPE = 'PROCEDURE'
ORDER BY ROUTINE_NAME;

-- Verify original sample data integrity

SELECT
    COUNT(*) AS TotalOrders,
    SUM(TotalCost) AS TotalRevenue,
    ROUND(AVG(TotalCost), 2) AS AverageOrderValue
FROM orders;

CALL GetMaxQuantity();

CALL CancelOrder(999);