SELECT
    c.CustomerID,
    c.FullName,
    o.OrderID,
    o.TotalCost AS Cost,
    m.MenuName,
    mi.ItemName,
    mi.ItemType AS Category
FROM customers AS c
INNER JOIN orders AS o
    ON c.CustomerID = o.CustomerID
INNER JOIN orderitems AS oi
    ON o.OrderID = oi.OrderID
INNER JOIN menuitems AS mi
    ON oi.MenuItemID = mi.MenuItemID
INNER JOIN menus AS m
    ON mi.MenuID = m.MenuID
WHERE o.TotalCost > 150
ORDER BY o.TotalCost ASC, mi.MenuItemID ASC;