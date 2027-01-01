USE LittleLemonDB;

CREATE OR REPLACE VIEW OrdersView AS
SELECT
    o.OrderID,
    SUM(oi.Quantity) AS Quantity,
    o.TotalCost AS Cost
FROM orders AS o
INNER JOIN orderitems AS oi
    ON o.OrderID = oi.OrderID
GROUP BY
    o.OrderID,
    o.TotalCost
HAVING SUM(oi.Quantity) > 2;