SELECT MenuName
FROM menus
WHERE MenuID = ANY (
    SELECT mi.MenuID
    FROM menuitems AS mi
    INNER JOIN orderitems AS oi
        ON mi.MenuItemID = oi.MenuItemID
    WHERE oi.Quantity > 2
)
ORDER BY MenuName;