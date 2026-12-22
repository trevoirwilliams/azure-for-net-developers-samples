-- Idempotent initialization for the six course sample products.
-- Run separately after migrations. Existing records are never overwritten.
SET IDENTITY_INSERT dbo.Products ON;
IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Id = 1)
	INSERT INTO dbo.Products (Id, Name, Category, Price, IsAvailable)
	VALUES (1, N'Wireless Mouse', N'Accessories', 24.99, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Id = 2)
	INSERT INTO dbo.Products (Id, Name, Category, Price, IsAvailable)
	VALUES (2, N'Mechanical Keyboard', N'Accessories', 79.99, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Id = 3)
	INSERT INTO dbo.Products (Id, Name, Category, Price, IsAvailable)
	VALUES (3, N'USB-C Hub', N'Accessories', 39.99, 0);

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Id = 4)
	INSERT INTO dbo.Products (Id, Name, Category, Price, IsAvailable)
	VALUES (4, N'Laptop Stand', N'Office', 34.99, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Id = 5)
	INSERT INTO dbo.Products (Id, Name, Category, Price, IsAvailable)
	VALUES (5, N'Desk Lamp', N'Office', 29.99, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE Id = 6)
	INSERT INTO dbo.Products (Id, Name, Category, Price, IsAvailable)
	VALUES (6, N'Desk Mat', N'Office', 14.99, 1);

SET IDENTITY_INSERT dbo.Products OFF;