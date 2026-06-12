-- ============================================================================
-- РАБОТАЕМ С БАЗОЙ UniversityDB
-- ============================================================================
USE UniversityDB;
GO

-- Очистка старых таблиц, если они были созданы криво
IF OBJECT_ID('StudentCourses', 'U') IS NOT NULL DROP TABLE StudentCourses;
IF OBJECT_ID('Students', 'U') IS NOT NULL DROP TABLE Students;
IF OBJECT_ID('Courses', 'U') IS NOT NULL DROP TABLE Courses;
GO

CREATE TABLE Students (
    StudentId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL, -- NVARCHAR вместо VARCHAR
    Age INT NOT NULL
);

CREATE TABLE Courses (
    CourseId INT PRIMARY KEY IDENTITY(1,1),
    Title NVARCHAR(100) NOT NULL, -- NVARCHAR вместо VARCHAR
    Credits INT NOT NULL
);

CREATE TABLE StudentCourses (
    StudentId INT FOREIGN KEY REFERENCES Students(StudentId),
    CourseId INT FOREIGN KEY REFERENCES Courses(CourseId),
    Grade INT NOT NULL,
    PRIMARY KEY (StudentId, CourseId)
);
GO

-- Добавляем букву N перед текстом
INSERT INTO Students (Name, Age) VALUES (N'Олег', 20), (N'Марія', 22), (N'Іван', 19), (N'Анна', 21), (N'Дмитро', 25);
INSERT INTO Courses (Title, Credits) VALUES (N'Бази Даних', 5), (N'Програмування', 6), (N'Математика', 4), (N'Дизайн', 3);
INSERT INTO StudentCourses (StudentId, CourseId, Grade) VALUES (1, 1, 85), (1, 2, 92), (2, 1, 95), (2, 3, 78), (3, 2, 81), (3, 3, 64), (4, 1, 91), (4, 2, 96), (4, 3, 88);
GO

-- Запросы 1-10
SELECT AVG(CAST(Age AS DECIMAL(4,2))) FROM Students;
SELECT c.Title, COUNT(sc.StudentId) FROM Courses c LEFT JOIN StudentCourses sc ON c.CourseId = sc.CourseId GROUP BY c.Title;
SELECT c.Title, MAX(sc.Grade) FROM Courses c INNER JOIN StudentCourses sc ON c.CourseId = sc.CourseId GROUP BY c.Title;
SELECT s.Name, SUM(c.Credits) FROM Students s INNER JOIN StudentCourses sc ON s.StudentId = sc.StudentId INNER JOIN Courses c ON sc.CourseId = c.CourseId GROUP BY s.Name;
SELECT s.Name FROM Students s INNER JOIN StudentCourses sc ON s.StudentId = sc.StudentId GROUP BY s.Name HAVING AVG(CAST(sc.Grade AS DECIMAL(5,2))) > 90;
SELECT c.Title FROM Courses c LEFT JOIN StudentCourses sc ON c.CourseId = sc.CourseId WHERE sc.StudentId IS NULL;
SELECT c.Title, COUNT(sc.StudentId) FROM Courses c LEFT JOIN StudentCourses sc ON c.CourseId = sc.CourseId AND sc.Grade > 80 GROUP BY c.Title;
SELECT TOP 1 Name, Age FROM Students ORDER BY Age DESC;
SELECT c.Title FROM Courses c INNER JOIN StudentCourses sc ON c.CourseId = sc.CourseId GROUP BY c.Title HAVING SUM(sc.Grade) > 300;
SELECT c.Title, AVG(CAST(sc.Grade AS DECIMAL(5,2))) FROM Courses c INNER JOIN StudentCourses sc ON c.CourseId = sc.CourseId GROUP BY c.Title HAVING AVG(CAST(sc.Grade AS DECIMAL(5,2))) < 80;
GO


-- ============================================================================
-- РАБОТАЕМ С БАЗОЙ ShopDB
-- ============================================================================
USE ShopDB;
GO

IF OBJECT_ID('Orders', 'U') IS NOT NULL DROP TABLE Orders;
GO

CREATE TABLE Orders ( 
    OrderId INT IDENTITY PRIMARY KEY, 
    CustomerId INT NOT NULL, 
    ProductId INT NOT NULL, 
    Quantity INT NOT NULL, 
    Price DECIMAL(10,2) NOT NULL, 
    OrderDate DATE NOT NULL 
); 
GO

INSERT INTO Orders (CustomerId, ProductId, Quantity, Price, OrderDate) VALUES
(1, 101, 5, 20.00, '2026-06-01'), (1, 102, 2, 150.00, '2026-06-01'), (2, 101, 12, 20.00, '2026-06-02'),
(2, 103, 1, 500.00, '2026-06-03'), (3, 102, 1, 150.00, '2026-06-02'), (4, 104, 3, 30.00, '2026-06-02'),
(1, 101, 4, 20.00, '2026-06-04'), (5, 105, 1, 1200.00, '2026-06-01'), (3, 102, 2, 150.00, '2026-06-05');
GO

-- Запросы Orders
SELECT ProductId, SUM(Quantity * Price) FROM Orders GROUP BY ProductId;
SELECT CustomerId, COUNT(OrderId) FROM Orders GROUP BY CustomerId;
SELECT CustomerId, SUM(Quantity * Price) FROM Orders GROUP BY CustomerId;
SELECT TOP 1 OrderDate, COUNT(OrderId) FROM Orders GROUP BY OrderDate ORDER BY COUNT(OrderId) DESC;
SELECT TOP 1 OrderDate, SUM(Quantity * Price) FROM Orders GROUP BY OrderDate ORDER BY SUM(Quantity * Price) DESC;
SELECT ProductId FROM Orders GROUP BY ProductId HAVING SUM(Quantity) >= 10;
SELECT CustomerId FROM Orders GROUP BY CustomerId HAVING SUM(Quantity * Price) > 1000;
SELECT CustomerId FROM Orders GROUP BY CustomerId HAVING COUNT(DISTINCT OrderDate) >= 3;
SELECT CustomerId FROM Orders GROUP BY CustomerId HAVING COUNT(OrderId) >= 5;
SELECT CustomerId FROM Orders GROUP BY CustomerId HAVING COUNT(DISTINCT ProductId) = 1;
GO


-- ============================================================================
-- РАБОТАЕМ С БАЗОЙ CollegeDB
-- ============================================================================
USE CollegeDB;
GO

IF OBJECT_ID('Marks', 'U') IS NOT NULL DROP TABLE Marks;
IF OBJECT_ID('Students', 'U') IS NOT NULL DROP TABLE Students;
GO

CREATE TABLE Students (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100), -- Изменено на NVARCHAR
    Age INT
);

CREATE TABLE Marks (
    Id INT PRIMARY KEY IDENTITY(1,1),
    StudentId INT FOREIGN KEY REFERENCES Students(Id),
    Mark INT
);
GO

INSERT INTO Students (Name, Age) VALUES (N'Іван', 20), (N'Петро', 21), (N'Олена', 20), (N'Анна', 22);
INSERT INTO Marks (StudentId, Mark) VALUES (1, 90), (1, 85), (2, 70), (2, 75), (3, 95), (3, 100), (4, 80);
GO

-- Запросы Students & Marks
SELECT * FROM Students WHERE Age > (SELECT AVG(CAST(Age AS DECIMAL(4,2))) FROM Students);
SELECT Age, COUNT(Id) FROM Students GROUP BY Age HAVING COUNT(Id) > 1;
SELECT s.Name FROM Students s INNER JOIN Marks m ON s.Id = m.StudentId GROUP BY s.Name HAVING AVG(CAST(m.Mark AS DECIMAL(5,2))) > 80;
SELECT s.Name FROM Students s INNER JOIN Marks m ON s.Id = m.StudentId GROUP BY s.Name HAVING MAX(m.Mark) > 90;
SELECT s.Name FROM Students s INNER JOIN Marks m ON s.Id = m.StudentId GROUP BY s.Name HAVING SUM(m.Mark) > 200;
SELECT COUNT(DISTINCT s.Id) FROM Students s WHERE s.Age = 20 AND s.Id IN (SELECT StudentId FROM Marks GROUP BY StudentId HAVING AVG(CAST(Mark AS DECIMAL(5,2))) > 85);
SELECT Mark, COUNT(StudentId) FROM Marks GROUP BY Mark HAVING COUNT(StudentId) > 1;
SELECT * FROM Students WHERE Age > (SELECT AVG(CAST(Age AS DECIMAL(4,2))) FROM Students);
GO


-- ============================================================================
-- РАБОТАЕМ С БАЗОЙ KitchenDB
-- ============================================================================
USE KitchenDB;
GO

IF OBJECT_ID('UserRecipes', 'U') IS NOT NULL DROP TABLE UserRecipes;
IF OBJECT_ID('RecipeIngredients', 'U') IS NOT NULL DROP TABLE RecipeIngredients;
IF OBJECT_ID('Ingredients', 'U') IS NOT NULL DROP TABLE Ingredients;
IF OBJECT_ID('Recipes', 'U') IS NOT NULL DROP TABLE Recipes;
IF OBJECT_ID('Users', 'U') IS NOT NULL DROP TABLE Users;
GO

CREATE TABLE Users (
    UserId INT PRIMARY KEY IDENTITY(1,1),
    Username NVARCHAR(50) NOT NULL -- Изменено на NVARCHAR
);

CREATE TABLE Recipes (
    RecipeId INT PRIMARY KEY IDENTITY(1,1),
    Title NVARCHAR(100) NOT NULL, -- Изменено на NVARCHAR
    TotalWeightGrams INT NOT NULL
);

CREATE TABLE Ingredients (
    IngredientId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL -- Изменено на NVARCHAR
);

CREATE TABLE RecipeIngredients (
    RecipeId INT FOREIGN KEY REFERENCES Recipes(RecipeId),
    IngredientId INT FOREIGN KEY REFERENCES Ingredients(IngredientId),
    PRIMARY KEY (RecipeId, IngredientId)
);

CREATE TABLE UserRecipes (
    UserId INT FOREIGN KEY REFERENCES Users(UserId),
    RecipeId INT FOREIGN KEY REFERENCES Recipes(RecipeId),
    PRIMARY KEY (UserId, RecipeId)
);
GO

INSERT INTO Users (Username) VALUES (N'Олена'), (N'Дмитро'), (N'Іван'), (N'Анна');
INSERT INTO Recipes (Title, TotalWeightGrams) VALUES (N'Борщ', 600), (N'Піца', 450), (N'Салат Цезар', 300), (N'Омлет', 200), (N'Паста', 400);
INSERT INTO Ingredients (Name) VALUES (N'Томати'), (N'Сир'), (N'Куряче філіал'), (N'Яйця'), (N'Буряк'), (N'Капуста'), (N'Макарони');
INSERT INTO RecipeIngredients (RecipeId, IngredientId) VALUES (1, 1), (1, 5), (1, 6), (1, 3), (2, 1), (2, 2), (2, 3), (3, 1), (3, 2), (3, 3), (4, 4), (5, 1), (5, 2), (5, 7);
INSERT INTO UserRecipes (UserId, RecipeId) VALUES (1, 1), (1, 2), (1, 3), (1, 5), (2, 2), (2, 4), (3, 5), (3, 2), (4, 1);
GO

-- Запросы Kitchen
SELECT DISTINCT u.Username FROM Users u INNER JOIN UserRecipes ur ON u.UserId = ur.UserId INNER JOIN RecipeIngredients ri ON ur.RecipeId = ri.RecipeId GROUP BY u.Username, ur.RecipeId HAVING COUNT(ri.IngredientId) > 3;
SELECT u.Username FROM Users u INNER JOIN UserRecipes ur ON u.UserId = ur.UserId GROUP BY u.Username HAVING COUNT(ur.RecipeId) > 3;
SELECT i.Name FROM Ingredients i INNER JOIN RecipeIngredients ri ON i.IngredientId = ri.IngredientId GROUP BY i.Name HAVING COUNT(ri.RecipeId) > 5;
SELECT r.Title FROM Recipes r INNER JOIN RecipeIngredients ri ON r.RecipeId = ri.RecipeId GROUP BY r.Title HAVING COUNT(ri.IngredientId) > 5;
SELECT TOP 1 u.Username FROM Users u INNER JOIN UserRecipes ur ON u.UserId = ur.UserId GROUP BY u.Username ORDER BY COUNT(ur.RecipeId) DESC;
SELECT DISTINCT i.Name FROM Ingredients i INNER JOIN RecipeIngredients ri ON i.IngredientId = ri.IngredientId INNER JOIN UserRecipes ur ON ri.RecipeId = ur.RecipeId WHERE ur.UserId = 3;
SELECT r.Title FROM Recipes r INNER JOIN RecipeIngredients ri ON r.RecipeId = ri.RecipeId WHERE r.TotalWeightGrams > 500 GROUP BY r.Title HAVING COUNT(ri.IngredientId) >= 3;
GO