USE LittleLemonDB;

DROP PROCEDURE IF EXISTS GetMaxQuantity;

DELIMITER $$

CREATE PROCEDURE GetMaxQuantity()
BEGIN
    SELECT MAX(OrderQuantity) AS `Max Quantity in Order`
    FROM (
        SELECT
            OrderID,
            SUM(Quantity) AS OrderQuantity
        FROM orderitems
        GROUP BY OrderID
    ) AS OrderQuantities;
END $$

DELIMITER ;

CALL GetMaxQuantity();