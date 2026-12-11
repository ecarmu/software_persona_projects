-- ============================================================================
-- PROJE: NovaStore E-Ticaret Veri Yönetim Sistemi
-- AÇIKLAMA: 5 Günlük SQL Eğitimi Bitirme Projesi (SQL Server / T-SQL)
-- ============================================================================

-- ============================================================================
-- BÖLÜM 1: VERİ TABANI TASARIMI (LOGICAL DESIGN VE DDL)
-- ============================================================================

-- 1. Veri Tabanı Oluşturma
IF DB_ID('NovaStoreDB') IS NULL
BEGIN
    CREATE DATABASE NovaStoreDB;
END;
GO

USE NovaStoreDB;
GO

-- Tekrar çalıştırılabilirlik için bağımlı tablolardan ana tablolara doğru temizlik
IF OBJECT_ID('dbo.vw_SiparisOzet', 'V') IS NOT NULL DROP VIEW dbo.vw_SiparisOzet;
IF OBJECT_ID('dbo.OrderDetails', 'U') IS NOT NULL DROP TABLE dbo.OrderDetails;
IF OBJECT_ID('dbo.Orders', 'U') IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID('dbo.Products', 'U') IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID('dbo.Customers', 'U') IS NOT NULL DROP TABLE dbo.Customers;
IF OBJECT_ID('dbo.Categories', 'U') IS NOT NULL DROP TABLE dbo.Categories;
GO

-- 2.A. Tablo: Categories (Kategoriler - Ana Tablo)
CREATE TABLE dbo.Categories (
    CategoryID   INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL
);
GO

-- 2.C. Tablo: Customers (Müşteriler - Ana Tablo)
CREATE TABLE dbo.Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName   VARCHAR(50) NOT NULL,
    City       VARCHAR(20),
    Email      VARCHAR(100) NOT NULL UNIQUE
);
GO

-- 2.B. Tablo: Products (Ürünler - Categories'e Bağımlı)
CREATE TABLE dbo.Products (
    ProductID   INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Price       DECIMAL(10,2) NOT NULL,
    Stock       INT NOT NULL CONSTRAINT DF_Products_Stock DEFAULT (0),
    CategoryID  INT NOT NULL,
    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryID) REFERENCES dbo.Categories(CategoryID)
);
GO

-- 2.D. Tablo: Orders (Siparişler - Customers'a Bağımlı)
CREATE TABLE dbo.Orders (
    OrderID     INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID  INT NOT NULL,
    OrderDate   DATETIME NOT NULL CONSTRAINT DF_Orders_OrderDate DEFAULT (GETDATE()),
    TotalAmount DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID)
);
GO

-- 2.E. Tablo: OrderDetails (Sipariş Detayları - Ara Tablo)
CREATE TABLE dbo.OrderDetails (
    DetailID  INT IDENTITY(1,1) PRIMARY KEY,
    OrderID   INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity  INT NOT NULL,
    CONSTRAINT FK_OrderDetails_Orders
        FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID),
    CONSTRAINT FK_OrderDetails_Products
        FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);
GO


-- ============================================================================
-- BÖLÜM 2: VERİ GİRİŞİ (DML - INSERT)
-- ============================================================================

-- Görev 1: 5 adet Kategori ekleme
INSERT INTO dbo.Categories (CategoryName) VALUES
('Elektronik'),
('Giyim'),
('Kitap'),
('Kozmetik'),
('Ev ve Yaşam');
GO

-- Görev 2: Her kategoriye ait toplam 15 Ürün ekleme
INSERT INTO dbo.Products (ProductName, Price, Stock, CategoryID) VALUES
-- Elektronik (CategoryID = 1)
('Kablosuz Bluetooth Kulaklık', 1499.90, 12, 1),
('Mekanik Oyuncu Klavyesi',     2250.00,  8, 1),
('Akıllı Saat Pro',             4500.00, 25, 1),
-- Giyim (CategoryID = 2)
('Oversize Pamuklu Tişört',      450.00, 45, 2),
('Kışlık Kapüşonlu Sweatshirt',  950.00, 15, 2),
('Slim Fit Kot Pantolon',       1200.00, 30, 2),
-- Kitap (CategoryID = 3)
('Veri Tabanı Sistemleri',       320.00, 18, 3),
('Temiz Kod (Clean Code)',       480.00,  5, 3),
('Algoritmalara Giriş',          550.00, 22, 3),
-- Kozmetik (CategoryID = 4)
('Nemlendirici Yüz Kremi',       390.00, 14, 4),
('C Vitamini Serum',             520.00, 35, 4),
('Güneş Koruyucu Krem SPF 50',   410.00, 19, 4),
-- Ev ve Yaşam (CategoryID = 5)
('Paslanmaz Çelik Termos',       680.00, 40, 5),
('LED Masa Lambası',             790.00,  9, 5),
('Seramik Kahve Kupa Seti',      340.00, 28, 5);
GO

-- Görev 3: 6 adet Müşteri kaydı oluşturma
INSERT INTO dbo.Customers (FullName, City, Email) VALUES
('Ahmet Yılmaz', 'İstanbul',  'ahmet.yilmaz@example.com'),
('Ayşe Demir',   'Ankara',    'ayse.demir@example.com'),
('Mehmet Kaya',  'İzmir',     'mehmet.kaya@example.com'),
('Zeynep Şahin', 'Bursa',     'zeynep.sahin@example.com'),
('Caner Öztürk', 'Antalya',   'caner.ozturk@example.com'),
('Elif Arslan',  'Eskişehir', 'elif.arslan@example.com');
GO

-- Görev 4: Farklı tarihlerde yapılmış 10 Sipariş ve Sipariş Detayları
INSERT INTO dbo.Orders (CustomerID, OrderDate, TotalAmount) VALUES
(1, '2026-10-15 10:30:00', 2139.90),
(2, '2026-10-28 14:15:00', 1300.00),
(3, '2026-11-05 09:45:00', 4500.00),
(1, '2026-11-12 16:20:00', 3410.00),
(4, '2026-11-20 11:05:00', 2300.00),
(5, '2026-11-28 19:40:00', 2260.00),
(2, '2026-12-02 13:10:00', 2810.00),
(6, '2026-12-05 15:50:00', 1440.00),
(3, '2026-12-08 18:00:00', 2999.80),
(1, '2026-12-10 12:00:00', 2690.00);
GO

INSERT INTO dbo.OrderDetails (OrderID, ProductID, Quantity) VALUES
-- Sipariş 1 (Ahmet Yılmaz): 1499.90*1 + 320.00*2 = 2139.90
(1,  1, 1),
(1,  7, 2),
-- Sipariş 2 (Ayşe Demir): 390.00*2 + 520.00*1 = 1300.00
(2, 10, 2),
(2, 11, 1),
-- Sipariş 3 (Mehmet Kaya): 4500.00*1 = 4500.00
(3,  3, 1),
-- Sipariş 4 (Ahmet Yılmaz): 2250.00*1 + 480.00*1 + 680.00*1 = 3410.00
(4,  2, 1),
(4,  8, 1),
(4, 13, 1),
-- Sipariş 5 (Zeynep Şahin): 450.00*3 + 950.00*1 = 2300.00
(5,  4, 3),
(5,  5, 1),
-- Sipariş 6 (Caner Öztürk): 790.00*2 + 340.00*2 = 2260.00
(6, 14, 2),
(6, 15, 2),
-- Sipariş 7 (Ayşe Demir): 1200.00*2 + 410.00*1 = 2810.00
(7,  6, 2),
(7, 12, 1),
-- Sipariş 8 (Elif Arslan): 550.00*2 + 340.00*1 = 1440.00
(8,  9, 2),
(8, 15, 1),
-- Sipariş 9 (Mehmet Kaya): 1499.90*2 = 2999.80
(9,  1, 2),
-- Sipariş 10 (Ahmet Yılmaz): 950.00*2 + 790.00*1 = 2690.00
(10, 5, 2),
(10, 14, 1);
GO


-- ============================================================================
-- BÖLÜM 3: SORGULAMA VE ANALİZ (DQL - SELECT VE JOINS)
-- ============================================================================

-- 1. Temel Listeleme:
-- Stok miktarı 20'den az olan ürünlerin adını ve stok miktarını,
-- stok miktarına göre AZALAN sırada listeleme.
SELECT
    ProductName AS UrunAdi,
    Stock       AS StokMiktari
FROM dbo.Products
WHERE Stock < 20
ORDER BY Stock DESC;
GO

-- 2. Veri Birleştirme (JOIN):
-- Hangi müşteri hangi tarihte sipariş vermiş?
-- (Müşteri Adı, Şehir, Sipariş Tarihi ve Toplam Tutar)
SELECT
    c.FullName    AS MusteriAdi,
    c.City        AS Sehir,
    o.OrderDate   AS SiparisTarihi,
    o.TotalAmount AS ToplamTutar
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o
    ON c.CustomerID = o.CustomerID
ORDER BY o.OrderDate DESC;
GO

-- 3. Çoklu Birleştirme ve Detay Raporu:
-- "Ahmet Yılmaz" isimli müşterinin aldığı ürünlerin isimlerini,
-- fiyatlarını ve kategorilerini listeleme.
SELECT
    c.FullName     AS MusteriAdi,
    o.OrderID      AS SiparisNo,
    p.ProductName  AS UrunAdi,
    p.Price        AS BirimFiyat,
    od.Quantity    AS Adet,
    cat.CategoryName AS Kategori
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o
    ON c.CustomerID = o.CustomerID
INNER JOIN dbo.OrderDetails AS od
    ON o.OrderID = od.OrderID
INNER JOIN dbo.Products AS p
    ON od.ProductID = p.ProductID
INNER JOIN dbo.Categories AS cat
    ON p.CategoryID = cat.CategoryID
WHERE c.FullName = 'Ahmet Yılmaz'
ORDER BY o.OrderDate, p.ProductName;
GO

-- 4. Gruplama ve Aggregate Fonksiyonlar:
-- Hangi kategoride toplam kaç adet ürün bulunuyor? (LEFT JOIN + GROUP BY + COUNT)
SELECT
    cat.CategoryName     AS KategoriAdi,
    COUNT(p.ProductID)   AS UrunSayisi
FROM dbo.Categories AS cat
LEFT JOIN dbo.Products AS p
    ON cat.CategoryID = p.CategoryID
GROUP BY cat.CategoryName
ORDER BY UrunSayisi DESC, cat.CategoryName ASC;
GO

-- 5. Ciro Analizi:
-- Her müşterinin şirkete kazandırdığı toplam ciro
-- (En çok harcama yapan müşteriden en aza doğru sıralı).
SELECT
    c.FullName                         AS MusteriAdi,
    c.City                             AS Sehir,
    COUNT(o.OrderID)                   AS SiparisSayisi,
    ISNULL(SUM(o.TotalAmount), 0.00)   AS ToplamCiro
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o
    ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.FullName, c.City
ORDER BY ToplamCiro DESC;
GO

-- 6. Zaman Analizi:
-- Bugünün tarihine göre siparişlerin üzerinden kaç gün geçtiğini hesaplama.
SELECT
    o.OrderID                           AS SiparisNo,
    c.FullName                          AS MusteriAdi,
    o.OrderDate                         AS SiparisTarihi,
    GETDATE()                           AS BugununTarihi,
    DATEDIFF(DAY, o.OrderDate, GETDATE()) AS GecenGunSayisi
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
    ON o.CustomerID = c.CustomerID
ORDER BY o.OrderDate DESC;
GO


-- ============================================================================
-- BÖLÜM 4: İLERİ SEVİYE VERİ TABANI NESNELERİ
-- ============================================================================

-- 1. View (Görünüm) Oluşturma:
-- Müşteri Adı, Sipariş Tarihi, Ürün Adı ve Adet bilgilerini tek tabloda getiren VIEW
CREATE VIEW dbo.vw_SiparisOzet
AS
SELECT
    c.FullName    AS MusteriAdi,
    o.OrderDate   AS SiparisTarihi,
    p.ProductName AS UrunAdi,
    od.Quantity   AS Adet
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o
    ON c.CustomerID = o.CustomerID
INNER JOIN dbo.OrderDetails AS od
    ON o.OrderID = od.OrderID
INNER JOIN dbo.Products AS p
    ON od.ProductID = p.ProductID;
GO

-- Oluşturulan VIEW'i test etmek için örnek sorgu:
SELECT *
FROM dbo.vw_SiparisOzet
ORDER BY SiparisTarihi DESC;
GO

-- 2. Yedekleme (Backup):
-- NovaStoreDB veri tabanının C:\Yedek\ klasörüne tam yedeğini alma komutu
-- Not: Çalıştırmadan önce C:\Yedek\ klasörünün mevcut olduğundan emin olunmalıdır.
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB_Yedek.bak'
WITH FORMAT,
     MEDIANAME = 'NovaStoreDB_BackupMedia',
     NAME = 'NovaStoreDB - Full Database Backup';
GO
