USE LittleLemonDB;


-- Create prepared statement

PREPARE GetOrderDetail FROM
'
SELECT
    o.OrderID,
    SUM(oi.Quantity) AS Quantity,
    o.TotalCost AS Cost
FROM orders AS o
INNER JOIN orderitems AS oi
    ON o.OrderID = oi.OrderID
WHERE o.CustomerID = ?
GROUP BY
    o.OrderID,
    o.TotalCost
ORDER BY o.OrderID
';

-- Assign customer ID
SET @id = 1;

-- Execute prepared statement

EXECUTE GetOrderDetail USING @id;

-- Test with different customers

SET @id = 2;
EXECUTE GetOrderDetail USING @id;
-- Test nonexistent customer
SET @id = 999;
EXECUTE GetOrderDetail USING @id;

DEALLOCATE PREPARE GetOrderDetail;