USE master;
GO
IF DB_ID('KutuphaneDB') IS NULL
    CREATE DATABASE KutuphaneDB;
GO
USE KutuphaneDB;
GO
DROP PROCEDURE IF EXISTS sp_KitapEkle;
DROP TABLE IF EXISTS Odunc;
DROP TABLE IF EXISTS Kitaplar;
DROP TABLE IF EXISTS Yazarlar;
DROP TABLE IF EXISTS Uyeler;
GO

CREATE TABLE Yazarlar (
    YazarID INT IDENTITY(1,1) PRIMARY KEY,
    AdSoyad NVARCHAR(80) NOT NULL
);
CREATE TABLE Kitaplar (
    KitapID INT IDENTITY(1,1) PRIMARY KEY,
    KitapAdi NVARCHAR(100) NOT NULL,
    YazarID INT NOT NULL FOREIGN KEY REFERENCES Yazarlar(YazarID),
    SayfaSayisi INT NOT NULL
);
CREATE TABLE Uyeler (
    UyeID INT IDENTITY(1,1) PRIMARY KEY,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    Sehir NVARCHAR(50) NOT NULL
);
CREATE TABLE Odunc (
    OduncID INT IDENTITY(1,1) PRIMARY KEY,
    UyeID INT NOT NULL FOREIGN KEY REFERENCES Uyeler(UyeID),
    KitapID INT NOT NULL FOREIGN KEY REFERENCES Kitaplar(KitapID),
    AlisTarihi DATE NOT NULL,
    IadeTarihi DATE NULL
);
GO

INSERT INTO Yazarlar (AdSoyad) VALUES
(N'Sabahattin Ali'), (N'Orhan Pamuk'), (N'Yaşar Kemal'), (N'Oğuz Atay'),
(N'Halide Edib Adıvar'), (N'Reşat Nuri Güntekin'), (N'Ahmet Hamdi Tanpınar'),
(N'Peyami Safa'), (N'Yusuf Atılgan'), (N'Elif Şafak');

INSERT INTO Kitaplar (KitapAdi, YazarID, SayfaSayisi) VALUES
(N'Kürk Mantolu Madonna', 1, 160), (N'Masumiyet Müzesi', 2, 592),
(N'İnce Memed', 3, 436), (N'Tutunamayanlar', 4, 724),
(N'Sinekli Bakkal', 5, 476), (N'Çalıkuşu', 6, 544),
(N'Huzur', 7, 392), (N'Fatih-Harbiye', 8, 136),
(N'Anayurt Oteli', 9, 108), (N'Aşk', 10, 420);

INSERT INTO Uyeler (Ad, Soyad, Sehir) VALUES
(N'Ali', N'Aksoy', N'İstanbul'), (N'Ece', N'Polat', N'Ankara'),
(N'Mert', N'Güneş', N'İzmir'), (N'İrem', N'Yıldız', N'İstanbul'),
(N'Kaan', N'Acar', N'Bursa'), (N'Derya', N'Tekin', N'Antalya'),
(N'Onur', N'Bulut', N'İstanbul'), (N'Sude', N'Erdem', N'Kocaeli'),
(N'Yusuf', N'Kaplan', N'Ankara'), (N'Melis', N'Uçar', N'İzmir');

INSERT INTO Odunc (UyeID, KitapID, AlisTarihi, IadeTarihi) VALUES
(1,1,'2026-09-01','2026-09-10'), (2,2,'2026-09-05','2026-09-25'),
(3,3,'2026-09-12','2026-09-30'), (4,4,'2026-10-01',NULL),
(5,5,'2026-10-07','2026-10-20'), (6,6,'2026-10-15',NULL),
(7,7,'2026-11-02','2026-11-14'), (8,8,'2026-11-10',NULL),
(9,9,'2026-11-20','2026-11-28'), (10,10,'2026-12-01',NULL),
(1,3,'2026-12-05',NULL), (2,1,'2026-12-10',NULL);
GO

SELECT * FROM Kitaplar;

SELECT * FROM Kitaplar WHERE SayfaSayisi > 400;

SELECT u.Ad, u.Soyad, k.KitapAdi, y.AdSoyad AS Yazar, o.AlisTarihi
FROM Odunc o
JOIN Uyeler u ON u.UyeID = o.UyeID
JOIN Kitaplar k ON k.KitapID = o.KitapID
JOIN Yazarlar y ON y.YazarID = k.YazarID;

SELECT Sehir, COUNT(*) AS UyeSayisi FROM Uyeler GROUP BY Sehir;

SELECT SUM(SayfaSayisi) AS ToplamSayfa, AVG(SayfaSayisi) AS OrtalamaSayfa
FROM Kitaplar;

SELECT KitapAdi, SayfaSayisi FROM Kitaplar
WHERE SayfaSayisi > (SELECT AVG(SayfaSayisi) FROM Kitaplar);

SELECT CONCAT(Ad, N' ', Soyad) AS AdSoyad, LEFT(Ad, 1) AS BasHarf,
       UPPER(Sehir) AS Sehir
FROM Uyeler;

SELECT OduncID, AlisTarihi,
       DATEDIFF(DAY, AlisTarihi, GETDATE()) AS GecenGun
FROM Odunc WHERE IadeTarihi IS NULL;

UPDATE Odunc SET IadeTarihi = GETDATE() WHERE OduncID = 4;
SELECT * FROM Odunc WHERE OduncID = 4;
GO

CREATE PROCEDURE sp_KitapEkle
    @KitapAdi NVARCHAR(100), @YazarID INT, @SayfaSayisi INT
AS
BEGIN
    INSERT INTO Kitaplar (KitapAdi, YazarID, SayfaSayisi)
    VALUES (@KitapAdi, @YazarID, @SayfaSayisi);
END;
GO
EXEC sp_KitapEkle N'Kuyucaklı Yusuf', 1, 220;
SELECT * FROM Kitaplar;
GO

CREATE TRIGGER trg_KitapSil ON Kitaplar
INSTEAD OF DELETE
AS
BEGIN
    DELETE FROM Odunc WHERE KitapID IN (SELECT KitapID FROM deleted);
    DELETE FROM Kitaplar WHERE KitapID IN (SELECT KitapID FROM deleted);
END;
GO
DELETE FROM Kitaplar WHERE KitapID = 10;
SELECT * FROM Kitaplar;
SELECT * FROM Odunc;
GO

CREATE INDEX IX_Kitaplar_KitapAdi ON Kitaplar(KitapAdi);
GO
