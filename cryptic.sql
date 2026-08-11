-- Degraded ("unready") Northwind: same data, cryptic names, no FKs, no descriptions.
-- Traps deliberately introduced:
--   t_or: THREE date columns d1/d2/d3 = Required/Order/Shipped (order non-obvious)
--   t_pr: c1/c2 = CategoryID/SupplierID, BOTH int (no way to tell which without docs)
--   t_od: m1/m2/m3 = UnitPrice/Quantity/Discount (which is the discount?)
IF DB_ID('NorthwindCryptic') IS NOT NULL
BEGIN
    ALTER DATABASE NorthwindCryptic SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NorthwindCryptic;
END
GO
CREATE DATABASE NorthwindCryptic;
GO
USE NorthwindCryptic;
GO
SELECT CustomerID AS k1, CompanyName AS a1, City AS a2, Country AS a3
INTO t_cu FROM Northwind.dbo.Customers;

SELECT EmployeeID AS k1, LastName AS a1, FirstName AS a2, ReportsTo AS r1, Country AS a3
INTO t_em FROM Northwind.dbo.Employees;

-- date trap: d1=Required, d2=Order, d3=Shipped ; c1=Customer(nchar), c2=Employee(int)
SELECT OrderID AS k1, CustomerID AS c1, EmployeeID AS c2,
       RequiredDate AS d1, OrderDate AS d2, ShippedDate AS d3,
       Freight AS n1, ShipCountry AS a1, ShipVia AS v1
INTO t_or FROM Northwind.dbo.Orders;

-- m1=UnitPrice, m2=Quantity, m3=Discount ; c1=OrderID, c2=ProductID (both int)
SELECT OrderID AS c1, ProductID AS c2, UnitPrice AS m1, Quantity AS m2, Discount AS m3
INTO t_od FROM Northwind.dbo.[Order Details];

-- c1=CategoryID, c2=SupplierID (both int) ; f1=Discontinued
SELECT ProductID AS k1, ProductName AS a1, CategoryID AS c1, SupplierID AS c2,
       UnitPrice AS m1, UnitsInStock AS i1, Discontinued AS f1
INTO t_pr FROM Northwind.dbo.Products;

SELECT CategoryID AS k1, CategoryName AS a1 INTO t_ca FROM Northwind.dbo.Categories;
SELECT ShipperID  AS k1, CompanyName  AS a1 INTO t_sh FROM Northwind.dbo.Shippers;
SELECT SupplierID AS k1, CompanyName  AS a1, Country AS a2 INTO t_su FROM Northwind.dbo.Suppliers;
GO
SELECT 't_or' AS tbl, COUNT(*) AS n FROM t_or
UNION ALL SELECT 't_od', COUNT(*) FROM t_od
UNION ALL SELECT 't_pr', COUNT(*) FROM t_pr;
GO
