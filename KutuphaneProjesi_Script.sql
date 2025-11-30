-- *** 1. PROJEYÝ SIFIRDAN BAÞLATMAK ÝÇÝN BU KOMUTLARI KULLANIN ***

-- Eðer veritabaný varsa, önce onu sil (DROP)
IF DB_ID('Kutuphane_veritabani') IS NOT NULL 
    DROP DATABASE Kutuphane_veritabani;
GO

-- Ardýndan veritabanýný yeniden oluþtur
CREATE DATABASE Kutuphane_veritabani;
GO


--Olusturdugumuz veritabanini kullanacagimizi belirtiyoruz
USE  Kutuphane_veritabani;
GO

-- ... (Buradan sonra CREATE TABLE komutlarýnýz baþlar)

/*Foreign Key bagimliliklarini kurarken hata almamak icin tablolari en az bagimli
olandan baslayarak sirayla olusturmaliyiz.*/

--1. Adresler Tablosu
CREATE TABLE ADRESLER (
	adres_id INT PRIMARY KEY IDENTITY(1,1),
	cadde NVARCHAR(100),
	sokak NVARCHAR(100),
	mahalle NVARCHAR(50),
	bina_no NVARCHAR(50),
	sehir NVARCHAR(50) NOT NULL,
	posta_kodu CHAR(5)
	);

--2. YAZARLAR Tablosu
CREATE TABLE YAZARLAR (
	yazar_id INT PRIMARY KEY IDENTITY(1,1),
	ad NVARCHAR(50) NOT NULL,
	soyad NVARCHAR(50) NOT NULL
	);

--3. KATEGORÝLER Tablosu
CREATE TABLE KATEGORILER (
	kategori_id INT PRIMARY KEY IDENTITY(1,1),
	TUR NVARCHAR(50) NOT NULL UNIQUE
	);

--4. YAYINEVLERI Tablosu
CREATE TABLE YAYINEVLERI (
	yayinevi_id INT PRIMARY KEY IDENTITY(1,1),
	ad NVARCHAR(100) NOT NULL UNIQUE,
	telefon NVARCHAR(15),

	adres_id INT UNIQUE NOT NULL,
	
	CONSTRAINT FK_Yayinevi_Adres
		FOREIGN KEY (adres_id) REFERENCES ADRESLER(adres_id)
	);

--5. UYELER Tablosu
CREATE TABLE UYELER (
	tc_no CHAR(11) PRIMARY KEY,
	ad NVARCHAR(50) NOT NULL,
	soyad NVARCHAR(50) NOT NULL,
	telefon NVARCHAR(15),
	e_posta NVARCHAR(100) UNIQUE,

	adres_id INT UNIQUE,

	CONSTRAINT FK_Uye_Adres
		FOREIGN KEY (adres_id) REFERENCES ADRESLER(adres_id)
	);

--6. KITAPLAR Tablosu
CREATE TABLE KITAPLAR (
	isbn CHAR(13) PRIMARY KEY,
	baslik NVARCHAR(200) NOT NULL,
	sayfa_sayisi INT,
	yayin_tarihi DATE,

	yayinevi_id INT NOT NULL,

	CONSTRAINT FK_Kitap_Yayinevi
		FOREIGN KEY (yayinevi_id) REFERENCES YAYINEVLERI(yayinevi_id)
	);

--7. KITAP_YAZAR Tablosu
CREATE TABLE KITAP_YAZAR (
	isbn CHAR(13) NOT NULL,
	yazar_id INT NOT NULL,

	PRIMARY KEY (isbn, yazar_id),

	CONSTRAINT FK_KY_Kitap
		FOREIGN KEY (isbn) REFERENCES KITAPLAR(isbn) ON DELETE CASCADE,
	CONSTRAINT FK_KY_Yazar
		FOREIGN KEY (yazar_id) REFERENCES YAZARLAR(yazar_id) ON DELETE CASCADE
	);

--8. KITAP_KATEGORI Tablosu
CREATE TABLE KITAP_KATEGORI (
	isbn CHAR(13) NOT NULL,
	kategori_id INT NOT NULL,

	PRIMARY KEY (isbn, kategori_id),

	CONSTRAINT FK_KK_Kitap
		FOREIGN KEY (isbn) REFERENCES KITAPLAR(iSbn) ON DELETE CASCADE,
	CONSTRAINT FK_KK_Kategori
		FOREIGN KEY (kaTegorÝ_id) REFERENCES KATEGORILER(kategorÝ_id) ON DELETE CASCADE
   );

--9. ODUNC_ISLEMLERI (
CREATE TABLE ODUNC_ISLEMELRI (
	islem_id INT PRIMARY KEY IDENTITY(1,1),
	odunc_tarihi DATE NOT NULL,
	teslim_tarihi DATE,

	uye_tc_no CHAR(11) NOT NULL,
	isbn CHAR(13) NOT NULL,

	CONSTRAINT FK_OI_Uye
		FOREIGN KEY (uye_tc_no) REFERENCES UYELER(tc_no),
	CONSTRAINT FK_OI_Kitap
		FOREIGN KEY (isbn) REFERENCES KITAPLAR(isbn)
	);

--ADRESLER (Adresler ID'leri otomatik 1,2,3... artacak)
INSERT INTO ADRESLER (cadde, sokak, sehir, posta_kodu) VALUES
('Cumhuriyet Cd.', 'Gül Sk.', 'Ýstanbul', '34000'), -- ID: 1 (Yayýnevi Adresi)
('Atatürk Blv.', 'Lale Sk.', 'Ankara', '06000'),    -- ID: 2 (Yayýnevi Adresi)
('Ýstiklal Cd.', 'Papatya Sk.', 'Ýzmir', '35000');   -- ID: 3 (Üye Adresi)

--YAZARLAR 
INSERT INTO YAZARLAR (ad, soyad) VALUES
('Halid Ziya', 'Uþaklýgil'), -- ID: 1
('Orhan', 'Pamuk'),         -- ID: 2
('Elif', 'Þafak');           -- ID: 3

--KATEGORILER
INSERT INTO KATEGORILER (tur) VALUES
('Roman'),                  -- ID: 1
('Edebiyat'),               -- ID: 2
('Tarih');                  -- ID: 3

-- YAYINEVLERI (adres_id: 1 ve 2 kullanýlýyor)
INSERT INTO YAYINEVLERI (ad, telefon, adres_id) VALUES 
('Can Yayýnlarý', '02121111111', 1), -- ID: 1, Adres: 1
('Yapý Kredi Yayýnlarý', '03122222222', 2); -- ID: 2, Adres: 2

-- UYELER (adres_id: 3 kullanýlýyor)
INSERT INTO UYELER (tc_no, ad, soyad, e_posta, adres_id) VALUES 
('12345678901', 'Ayþe', 'Yýlmaz', 'ayse@mail.com', 3);

-- KITAPLAR (yayinevi_id: 1 ve 2 kullanýlýyor)
INSERT INTO KITAPLAR (isbn, baslik, sayfa_sayisi, yayin_tarihi, yayinevi_id) VALUES 
('9789750712345', 'Aþk-ý Memnu', 450, '2020-05-15', 1), -- Yayinevi ID: 1
('9789750723456', 'Siyah Kelebek', 280, '2022-01-20', 2); -- Yayinevi ID: 2

-- KITAP_YAZAR (Aþk-ý Memnu'yu Halid Ziya'ya (ID: 1) baðla)
INSERT INTO KITAP_YAZAR (isbn, yazar_id) VALUES 
('9789750712345', 1);
INSERT INTO KITAP_YAZAR (isbn, yazar_id) VALUES 
('9789750723456', 2);

-- KITAP_KATEGORI (Aþk-ý Memnu'yu Roman (ID: 1) ve Edebiyat'a (ID: 2) baðla)
INSERT INTO KITAP_KATEGORI (isbn, kategori_id) VALUES 
('9789750712345', 1),
('9789750712345', 2);

/*
-- Tüm kitaplarý, yayýnevini ve yazarýný gösteren sorgu
SELECT 
    K.baslik AS Kitap_Adi,
    YAY.ad AS Yayinevi_Adi,
    CONCAT(YAZ.ad, ' ', YAZ.soyad) AS Yazar_Adi
FROM 
    KITAPLAR K
JOIN 
    YAYINEVLERI YAY ON K.yayinevi_id = YAY.yayinevi_id
JOIN 
    KITAP_YAZAR KY ON K.isbn = KY.isbn
JOIN 
    YAZARLAR YAZ ON KY.yazar_id = YAZ.yazar_id;

-- Örneðin 'Aþk-ý Memnu' kitabýnýn tüm kategorilerini listeleyelim.
SELECT 
    K.baslik AS Kitap_Adý,
    KAT.tur AS Kategori
FROM 
    KITAPLAR K
JOIN 
    KITAP_KATEGORI KK ON K.isbn = KK.isbn -- Ara tabloya baðlandýk
JOIN 
    KATEGORILER KAT ON KK.kategori_id = KAT.kategori_id -- Kategorileri çektik
WHERE 
    K.baslik = 'Aþk-ý Memnu';

SELECT TOP 1 -- SQL Server'da en üstteki kaydý çeker
    YAY.ad AS Yayinevi_Adý,
    COUNT(K.isbn) AS Toplam_Kitap_Sayýsý
FROM 
    YAYINEVLERI YAY
JOIN 
    KITAPLAR K ON YAY.yayinevi_id = K.yayinevi_id
GROUP BY 
    YAY.ad -- Yayýnevi adýna göre grupla
ORDER BY 
    Toplam_Kitap_Sayýsý DESC; -- Kitap sayýsýna göre büyükten küçüðe sýrala

-- Amacýmýz ODUNC_ISLEMLERI tablosunda kaydý olmayan üyeleri bulmak.
SELECT 
    U.tc_no,
    U.ad,
    U.soyad
FROM 
    UYELER U
LEFT JOIN -- Tüm üyeleri getir (sol tablo) ve ödünç iþlemleriyle eþleþtir
    ODUNC_ISLEMELRI OI ON U.tc_no = OI.uye_tc_no
WHERE 
    OI.islem_id IS NULL; -- Eþleþme bulamayanlarý (yani hiç iþlem yapmayanlarý) filtrele
	*/

--Veri setini güçlendireceðiz, daha fazla veri ekleyeceðiz. Ama bundan önce var olan verileri silme iþlemi gerçekleþtireceðiz.
USE Kutuphane_veritabani;
GO

-- Baðýmlý tablolardan silme iþlemi
DELETE FROM ODUNC_ISLEMELRI;
DELETE FROM KITAP_YAZAR;
DELETE FROM KITAP_KATEGORI;
DELETE FROM KITAPLAR;

-- Baðýmsýz tablolardan silme iþlemi
DELETE FROM YAYINEVLERI;
DELETE FROM UYELER;
DELETE FROM KATEGORILER;
DELETE FROM YAZARLAR;
DELETE FROM ADRESLER;

-- IDENTITY (otomatik artan PK) sayaçlarýný sýfýrlama
DBCC CHECKIDENT ('ADRESLER', RESEED, 0);
DBCC CHECKIDENT ('YAZARLAR', RESEED, 0);
DBCC CHECKIDENT ('KATEGORILER', RESEED, 0);
DBCC CHECKIDENT ('YAYINEVLERI', RESEED, 0);
GO

-- Not: UYELER ve KITAPLAR'ýn PK'larý (TC ve ISBN) IDENTITY olmadýðý için sýfýrlanmasýna gerek yoktur.

INSERT INTO ADRESLER (cadde, sokak, mahalle, bina_no, sehir, posta_kodu) VALUES 
('Millet Cd.', 'Yüce Sk.', 'Kýzýlay', '15', 'Ankara', '06420'), 
('Baðdat Cd.', 'Güneþ Sk.', 'Kadýköy', '45', 'Ýstanbul', '34710'),
('Kordon Blv.', 'Deniz Sk.', 'Alsancak', '22', 'Ýzmir', '35220'),
('Zafer Cd.', 'Öz Sk.', 'Çarþý', '8', 'Bursa', '16050'),
('Adalet Sk.', 'Hukuk Cd.', 'Konak', '10', 'Ýzmir', '35000'),
('Lale Sk.', 'Çiçek Cd.', 'Yenimahalle', '3', 'Ankara', '06500'),
('Akasya Sk.', 'Park Cd.', 'Beþiktaþ', '12', 'Ýstanbul', '34353'),
('Sedir Sk.', 'orman Cd.', 'Bornova', '5', 'Ýzmir', '35040'),
('Ýnci Sk.', 'Gül Cd.', 'Nilüfer', '9', 'Bursa', '16110'),
('Kýbrýs Sk.', 'Barýþ Cd.', 'Muratpaþa', '1', 'Antalya', '07030'),
('Þafak Sk.', 'Yýldýz Cd.', 'Çankaya', '18', 'Ankara', '06690'),
('Papatya Sk.', 'Menekþe Cd.', 'Þiþli', '2', 'Ýstanbul', '34360'),
('Gediz Sk.', 'Ege Cd.', 'Karþýyaka', '7', 'Ýzmir', '35580'),
('Meriç Sk.', 'Tuna Cd.', 'Osmangazi', '11', 'Bursa', '16070'),
('Fýrat Sk.', 'Dicle Cd.', 'Kepez', '4', 'Antalya', '07260'),
('Ihlamur Sk.', 'Liman Cd.', 'Denizli', '6', 'Denizli', '20010'),
('Sardunya Sk.', 'Akdeniz Cd.', 'Adana', '14', 'Adana', '01100'),
('Defne Sk.', 'Marmara Cd.', 'Kocaeli', '17', 'Kocaeli', '41040'),
('Gök Sk.', 'Bulut Cd.', 'Samsun', '21', 'Samsun', '55010'),
('Mavi Sk.', 'Yeþil Cd.', 'Gaziantep', '25', 'Gaziantep', '27010'),
('Gümüþ Sk.', 'Altýn Cd.', 'Konya', '30', 'Konya', '42010'),
('Bakýr Sk.', 'Bronz Cd.', 'Eskiþehir', '35', 'Eskiþehir', '26010'),
('Çam Sk.', 'Meþe Cd.', 'Trabzon', '40', 'Trabzon', '61040'),
('Söðüt Sk.', 'Kavak Cd.', 'Diyarbakýr', '42', 'Diyarbakýr', '21010'),
('Nar Sk.', 'Ayva Cd.', 'Malatya', '47', 'Malatya', '44010'),
('Erguvan Sk.', 'Manolya Cd.', 'Mersin', '51', 'Mersin', '33010'),
('Zambak Sk.', 'Kardelen Cd.', 'Kayseri', '55', 'Kayseri', '38010'),
('Nilüfer Sk.', 'Günebakan Cd.', 'Rize', '58', 'Rize', '53010'),
('Gelincik Sk.', 'Krizantem Cd.', 'Balýkesir', '62', 'Balýkesir', '10010'),
('Menekþe Sk.', 'Begonya Cd.', 'Çanakkale', '65', 'Çanakkale', '17010'),
('Leylak Sk.', 'Sümbül Cd.', 'Hatay', '70', 'Hatay', '31010'),
('Akasya Sk.', 'Kayýn Cd.', 'Ordu', '75', 'Ordu', '52010'),
('Kiraz Sk.', 'Viþne Cd.', 'Sakarya', '80', 'Sakarya', '54010'),
('Þeftali Sk.', 'Kayýsý Cd.', 'Tekirdað', '85', 'Tekirdað', '59010'),
('Ananas Sk.', 'Muz Cd.', 'Zonguldak', '90', 'Zonguldak', '67010'),
('Avokado Sk.', 'Hurma Cd.', 'Van', '95', 'Van', '65010'),
('Böðürtlen Sk.', 'Ahududu Cd.', 'Afyon', '99', 'Afyon', '03010'),
('Kuþburnu Sk.', 'Iðde Cd.', 'Sivas', '103', 'Sivas', '58010'),
('Karadut Sk.', 'Beyazdut Cd.', 'Tokat', '107', 'Tokat', '60010'),
('Elma Sk.', 'Armut Cd.', 'Aydýn', '110', 'Aydýn', '09010'),
('Erik Sk.', 'Ayva Cd.', 'Muðla', '115', 'Muðla', '48010'),
('Palamut Sk.', 'Çýnar Cd.', 'Edirne', '118', 'Edirne', '22010'),
('Ladin Sk.', 'Köknar Cd.', 'Kütahya', '121', 'Kütahya', '43010'),
('Mimoza Sk.', 'Piton Cd.', 'Aksaray', '125', 'Aksaray', '68010'),
('Sincap Sk.', 'Kirpi Cd.', 'Aðrý', '128', 'Aðrý', '04010'),
('Baykuþ Sk.', 'Kartal Cd.', 'Çorum', '131', 'Çorum', '19010'),
('Kelebek Sk.', 'Arý Cd.', 'Giresun', '135', 'Giresun', '28010'),
('Yunus Sk.', 'Fok Cd.', 'Isparta', '138', 'Isparta', '32010'),
('Devekuþu Sk.', 'Tavuk Cd.', 'Karabük', '141', 'Karabük', '78010'),
('Fil Sk.', 'Ceylan Cd.', 'Kars', '145', 'Kars', '36010'),
('Kaplan Sk.', 'Leopar Cd.', 'Mardin', '148', 'Mardin', '47100'),
('Ayý Sk.', 'Kurt Cd.', 'Siirt', '151', 'Siirt', '56010'),
('Tilki Sk.', 'Çakal Cd.', 'Uþak', '155', 'Uþak', '64010'),
('Ördek Sk.', 'Kaz Cd.', 'Yozgat', '158', 'Yozgat', '66010'),
('Kuðu Sk.', 'Flamingo Cd.', 'Çankýrý', '161', 'Çankýrý', '18010'),
('Þahin Sk.', 'Doðan Cd.', 'Gümüþhane', '165', 'Gümüþhane', '29010'),
('Serçe Sk.', 'Kumru Cd.', 'Hakkari', '168', 'Hakkari', '30000'),
('Bülbül Sk.', 'Kanarya Cd.', 'Kastamonu', '171', 'Kastamonu', '37010'),
('Papaðan Sk.', 'Güvercin Cd.', 'Kilis', '175', 'Kilis', '79010'),
('Timsah Sk.', 'Kertenkele Cd.', 'Nevþehir', '178', 'Nevþehir', '50010'),
('Salyangoz Sk.', 'Solucan Cd.', 'Sinop', '181', 'Sinop', '57010'),
('Çekirge Sk.', 'Ateþböceði Cd.', 'Tunceli', '185', 'Tunceli', '62010'),
('Akrep Sk.', 'Örümcek Cd.', 'Bartýn', '188', 'Bartýn', '74010'),
('Kobra Sk.', 'Engerek Cd.', 'Ardahan', '191', 'Ardahan', '75010'),
('Deve Sk.', 'Lama Cd.', 'Bayburt', '195', 'Bayburt', '69010'),
('Aslan Sk.', 'Ceylan Cd.', 'Karaman', '198', 'Karaman', '70010'),
('Zebra Sk.', 'Gergedan Cd.', 'Gümüþhane', '201', 'Gümüþhane', '29000'),
('Panda Sk.', 'Koala Cd.', 'Iðdýr', '205', 'Iðdýr', '76010'),
('Kirpi Sk.', 'Sincap Cd.', 'Karabük', '208', 'Karabük', '78000'),
('Sansar Sk.', 'Gelincik Cd.', 'Kilis', '211', 'Kilis', '79000'),
('Vaþak Sk.', 'Puma Cd.', 'Osmaniye', '215', 'Osmaniye', '80010'),
('Aðustos Böceði Sk.', 'Cýrcýr Böceði Cd.', 'Yalova', '218', 'Yalova', '77010'),
('Balina Sk.', 'Köpekbalýðý Cd.', 'Kýrýkkale', '221', 'Kýrýkkale', '71010'),
('Ahtapot Sk.', 'Mürekkepbalýðý Cd.', 'Muþ', '225', 'Muþ', '49010'),
('Istakoz Sk.', 'Yengeç Cd.', 'Bingöl', '228', 'Bingöl', '12000'),
('Kýzýlcýk Sk.', 'Böðürtlen Cd.', 'Bitlis', '231', 'Bitlis', '13000'),
('Ahlat Sk.', 'Alýç Cd.', 'Sivas', '235', 'Sivas', '58000'),
('Ihlamur Sk.', 'Ladin Cd.', 'Kütahya', '238', 'Kütahya', '43000'),
('Sardunya Sk.', 'Begonya Cd.', 'Malatya', '241', 'Malatya', '44000'),
('Gül Sk.', 'Lale Cd.', 'Konya', '245', 'Konya', '42000'),
('Papatya Sk.', 'Menekþe Cd.', 'Eskiþehir', '248', 'Eskiþehir', '26000'),
('Nergis Sk.', 'Zambak Cd.', 'Trabzon', '251', 'Trabzon', '61000'),
('Orkide Sk.', 'Sümbül Cd.', 'Diyarbakýr', '255', 'Diyarbakýr', '21000'),
('Yýldýz Sk.', 'Ay Cd.', 'Van', '258', 'Van', '65000'),
('Gökkuþaðý Sk.', 'Þimþek Cd.', 'Adana', '261', 'Adana', '01000'),
('Rüya Sk.', 'Hayal Cd.', 'Samsun', '265', 'Samsun', '55000'),
('Umut Sk.', 'Sevgi Cd.', 'Gaziantep', '268', 'Gaziantep', '27000'),
('Barýþ Sk.', 'Huzur Cd.', 'Mersin', '271', 'Mersin', '33000'),
('Neþe Sk.', 'Mutluluk Cd.', 'Kayseri', '275', 'Kayseri', '38000'),
('Iþýk Sk.', 'Gölge Cd.', 'Rize', '278', 'Rize', '53000'),
('Ateþ Sk.', 'Su Cd.', 'Balýkesir', '281', 'Balýkesir', '10000'),
('Toprak Sk.', 'Hava Cd.', 'Çanakkale', '285', 'Çanakkale', '17000'),
('Dað Sk.', 'Deniz Cd.', 'Hatay', '288', 'Hatay', '31000'),
('Ova Sk.', 'Yayla Cd.', 'Ordu', '291', 'Ordu', '52000'),
('Güneþ Sk.', 'Ay Sk.', 'Sakarya', '295', 'Sakarya', '54000'),
('Yýldýz Sk.', 'Gezegen Cd.', 'Tekirdað', '298', 'Tekirdað', '59000'),
('Samanyolu Sk.', 'Kutup Yýldýzý Cd.', 'Zonguldak', '301', 'Zonguldak', '67000'),
('Kýzýl Gezegen Sk.', 'Mavi Gezegen Cd.', 'Afyon', '305', 'Afyon', '03000'),
('Dünya Sk.', 'Mars Cd.', 'Sivas', '308', 'Sivas', '58000'),
('Venüs Sk.', 'Jüpiter Cd.', 'Tokat', '311', 'Tokat', '60000'),
('Satürn Sk.', 'Uranüs Cd.', 'Aydýn', '315', 'Aydýn', '09000'),
('Neptün Sk.', 'Plüton Cd.', 'Muðla', '318', 'Muðla', '48000'),
('Komet Sk.', 'Asteroid Cd.', 'Edirne', '321', 'Edirne', '22000'),
('Meteor Sk.', 'Kuyruklu Yýldýz Cd.', 'Kütahya', '325', 'Kütahya', '43000'),
('Kara Delik Sk.', 'Beyaz Cüce Cd.', 'Aksaray', '328', 'Aksaray', '68000'),
('Galaksi Sk.', 'Nebula Cd.', 'Aðrý', '331', 'Aðrý', '04000'),
('Uzay Gemisi Sk.', 'Roket Cd.', 'Çorum', '335', 'Çorum', '19000'),
('Ay Iþýðý Sk.', 'Güneþ Iþýðý Cd.', 'Giresun', '338', 'Giresun', '28000'),
('Yýldýz Tozu Sk.', 'Kozmik Toz Cd.', 'Isparta', '341', 'Isparta', '32000'),
('Güneþ Sistemi Sk.', 'Samanyolu Galaksisi Cd.', 'Karabük', '345', 'Karabük', '78000'),
('Kuzey Kutbu Sk.', 'Güney Kutbu Cd.', 'Kars', '348', 'Kars', '36000'),
('Sýcak Çöl Sk.', 'Soðuk Çöl Cd.', 'Mardin', '351', 'Mardin', '47000'),
('Orman Sk.', 'Çayýr Cd.', 'Siirt', '355', 'Siirt', '56000'),
('Nehir Sk.', 'Göl Cd.', 'Uþak', '358', 'Uþak', '64000'),
('Tepe Sk.', 'Vadi Cd.', 'Yozgat', '361', 'Yozgat', '66000'),
('Kanyon Sk.', 'Fiyort Cd.', 'Çankýrý', '365', 'Çankýrý', '18000'),
('Ada Sk.', 'Yarýmada Cd.', 'Gümüþhane', '368', 'Gümüþhane', '29000'),
('Volkan Sk.', 'Maðara Cd.', 'Hakkari', '371', 'Hakkari', '30000'),
('Kýyý Sk.', 'Plaj Cd.', 'Kastamonu', '375', 'Kastamonu', '37000'),
('Pusula Sk.', 'Harita Cd.', 'Kilis', '378', 'Kilis', '79000'),
('Hazine Sk.', 'Define Cd.', 'Nevþehir', '381', 'Nevþehir', '50000'),
('Þato Sk.', 'Kale Cd.', 'Sinop', '385', 'Sinop', '57000'),
('Saray Sk.', 'Konak Cd.', 'Tunceli', '388', 'Tunceli', '62000'),
('Müze Sk.', 'Sanat Galerisi Cd.', 'Bartýn', '391', 'Bartýn', '74000'),
('Kütüphane Sk.', 'Kitapçý Cd.', 'Ardahan', '395', 'Ardahan', '75000'),
('Okul Sk.', 'Üniversite Cd.', 'Bayburt', '398', 'Bayburt', '69000'),
('Fabrika Sk.', 'Atölye Cd.', 'Karaman', '401', 'Karaman', '70000'),
('Stadyum Sk.', 'Spor Salonu Cd.', 'Gümüþhane', '405', 'Gümüþhane', '29000'),
('Park Sk.', 'Bahçe Cd.', 'Iðdýr', '408', 'Iðdýr', '76000'),
('Hastane Sk.', 'Eczane Cd.', 'Karabük', '411', 'Karabük', '78000'),
('Banka Sk.', 'Postane Cd.', 'Kilis', '415', 'Kilis', '79000'),
('Otel Sk.', 'Pansiyon Cd.', 'Osmaniye', '418', 'Osmaniye', '80000'),
('Restoran Sk.', 'Kafe Cd.', 'Yalova', '421', 'Yalova', '77000'),
('Maðaza Sk.', 'Alýþveriþ Merkezi Cd.', 'Kýrýkkale', '425', 'Kýrýkkale', '71000'),
('Sinema Sk.', 'Tiyatro Cd.', 'Muþ', '428', 'Muþ', '49000'),
('Havuz Sk.', 'Sauna Cd.', 'Bingöl', '431', 'Bingöl', '12000'),
('Fitness Sk.', 'Yoga Cd.', 'Bitlis', '435', 'Bitlis', '13000');

INSERT INTO YAZARLAR (ad, soyad) VALUES 
('Ahmet Hamdi', 'Tanpýnar'), -- ID: 1
('Peyami', 'Safa'),        -- ID: 2
('Yaþar', 'Kemal'),         -- ID: 3
('Amin', 'Maalouf'),        -- ID: 4
('Donna', 'Tartt'),         -- ID: 5
('J.K.', 'Rowling'),        -- ID: 6
('George', 'Orwell'),       -- ID: 7
('Fyodor', 'Dostoyevski'),  -- ID: 8
('Virginia', 'Woolf'),      -- ID: 9
('Harper', 'Lee');          -- ID: 10

INSERT INTO KATEGORILER (tur) VALUES 
('Klasik Roman'),           -- ID: 1
('Fantastik Kurgu'),        -- ID: 2
('Polisiye & Gerilim'),     -- ID: 3
('Tarihi Roman'),           -- ID: 4
('Deneme & Ýnceleme');      -- ID: 5

INSERT INTO YAYINEVLERI (ad, telefon, adres_id) VALUES 
('Ýletiþim Yayýnlarý', '02124441111', 1), -- ID: 1
('Everest Yayýnlarý', '02165552222', 2),  -- ID: 2
('Alfa Yayýnlarý', '03126663333', 3),     -- ID: 3
('Pegasus Yayýnlarý', '02127774444', 4),  -- ID: 4
('Kýrmýzý Kedi Yayýnevi', '02328885555', 5); -- ID: 5

INSERT INTO UYELER (tc_no, ad, soyad, e_posta, telefon, adres_id) VALUES 
('10000000006', 'Deniz', 'Aydýn', 'deniz.aydin@mail.com', '5301000006', 6),
('10000000007', 'Mert', 'Güler', 'mert.guler@mail.com', '5301000007', 7),
('10000000008', 'Selin', 'Özdemir', 'selin.ozdemir@mail.com', '5301000008', 8),
('10000000009', 'Ege', 'Kaya', 'ege.kaya@mail.com', '5301000009', 9),
('10000000010', 'Zeynep', 'Demir', 'zeynep.demir@mail.com', '5301000010', 10),
('10000000011', 'Can', 'Akýn', 'can.akin@mail.com', '5301000011', 11),
('10000000012', 'Aslý', 'Tuna', 'asli.tuna@mail.com', '5301000012', 12),
('10000000013', 'Bora', 'Çelik', 'bora.celik@mail.com', '5301000013', 13),
('10000000014', 'Gizem', 'Yavuz', 'gizem.yavuz@mail.com', '5301000014', 14),
('10000000015', 'Kaan', 'Ersoy', 'kaan.ersoy@mail.com', '5301000015', 15),
('10000000016', 'Leyla', 'Koç', 'leyla.koc@mail.com', '5301000016', 16),
('10000000017', 'Emre', 'Kurt', 'emre.kurt@mail.com', '5301000017', 17),
('10000000018', 'Damla', 'Þahin', 'damla.sahin@mail.com', '5301000018', 18),
('10000000019', 'Furkan', 'Yýldýz', 'furkan.yildiz@mail.com', '5301000019', 19),
('10000000020', 'Ceren', 'Bulut', 'ceren.bulut@mail.com', '5301000020', 20),
('10000000021', 'Ali', 'Deniz', 'ali.deniz@mail.com', '5301000021', 21),
('10000000022', 'Ayþe', 'Kara', 'ayse.kara@mail.com', '5301000022', 22),
('10000000023', 'Burak', 'Aslan', 'burak.aslan@mail.com', '5301000023', 23),
('10000000024', 'Dilek', 'Tilki', 'dilek.tilki@mail.com', '5301000024', 24),
('10000000025', 'Hasan', 'Kurtuluþ', 'hasan.kurtulus@mail.com', '5301000025', 25),
('10000000026', 'Ýrem', 'Þen', 'irem.sen@mail.com', '5301000026', 26),
('10000000027', 'Kerem', 'Uslu', 'kerem.uslu@mail.com', '5301000027', 27),
('10000000028', 'Melis', 'Yaman', 'melis.yaman@mail.com', '5301000028', 28),
('10000000029', 'Ozan', 'Polat', 'ozan.polat@mail.com', '5301000029', 29),
('10000000030', 'Pelin', 'Güneþ', 'pelin.gunes@mail.com', '5301000030', 30),
('10000000031', 'Rýza', 'Öz', 'riza.oz@mail.com', '5301000031', 31),
('10000000032', 'Sevgi', 'Ay', 'sevgi.ay@mail.com', '5301000032', 32),
('10000000033', 'Tufan', 'Toprak', 'tufan.toprak@mail.com', '5301000033', 33),
('10000000034', 'Umut', 'Su', 'umut.su@mail.com', '5301000034', 34),
('10000000035', 'Vildan', 'Ateþ', 'vildan.ates@mail.com', '5301000035', 35),
('10000000036', 'Yasin', 'Doðan', 'yasin.dogan@mail.com', '5301000036', 36),
('10000000037', 'Zehra', 'Koçak', 'zehra.kocak@mail.com', '5301000037', 37),
('10000000038', 'Bilal', 'Þimþek', 'bilal.simsek@mail.com', '5301000038', 38),
('10000000039', 'Gamze', 'Çiçek', 'gamze.cicek@mail.com', '5301000039', 39),
('10000000040', 'Hakan', 'Sarý', 'hakan.sari@mail.com', '5301000040', 40),
('10000000041', 'Jale', 'Yeþil', 'jale.yesil@mail.com', '5301000041', 41),
('10000000042', 'Kemal', 'Mavi', 'kemal.mavi@mail.com', '5301000042', 42),
('10000000043', 'Lale', 'Mor', 'lale.mor@mail.com', '5301000043', 43),
('10000000044', 'Metin', 'Siyah', 'metin.siyah@mail.com', '5301000044', 44),
('10000000045', 'Nisa', 'Beyaz', 'nisa.beyaz@mail.com', '5301000045', 45),
('10000000046', 'Onur', 'Gri', 'onur.gri@mail.com', '5301000046', 46),
('10000000047', 'Pýnar', 'Kýrmýzý', 'pinar.kirmizi@mail.com', '5301000047', 47),
('10000000048', 'Ramazan', 'Turuncu', 'ramazan.turuncu@mail.com', '5301000048', 48),
('10000000049', 'Seda', 'Pembe', 'seda.pembe@mail.com', '5301000049', 49),
('10000000050', 'Tarýk', 'Eflatun', 'tarik.eflatun@mail.com', '5301000050', 50),
('10000000051', 'Utku', 'Bej', 'utku.bej@mail.com', '5301000051', 51),
('10000000052', 'Vera', 'Lila', 'vera.lila@mail.com', '5301000052', 52),
('10000000053', 'Yavuz', 'Açýk', 'yavuz.acik@mail.com', '5301000053', 53),
('10000000054', 'Ziya', 'Koyu', 'ziya.koyu@mail.com', '5301000054', 54),
('10000000055', 'Buket', 'Geniþ', 'buket.genis@mail.com', '5301000055', 55),
('10000000056', 'Cem', 'Dar', 'cem.dar@mail.com', '5301000056', 56),
('10000000057', 'Didem', 'Uzun', 'didem.uzun@mail.com', '5301000057', 57),
('10000000058', 'Emel', 'Kýsa', 'emel.kisa@mail.com', '5301000058', 58),
('10000000059', 'Fýrat', 'Hýzlý', 'firat.hizli@mail.com', '5301000059', 59),
('10000000060', 'Gizay', 'Yavaþ', 'gizay.yavas@mail.com', '5301000060', 60),
('10000000061', 'Hüseyin', 'Sýcak', 'huseyin.sicak@mail.com', '5301000061', 61),
('10000000062', 'Irmak', 'Soðuk', 'irmak.soguk@mail.com', '5301000062', 62),
('10000000063', 'Jülide', 'Tatlý', 'julide.tatli@mail.com', '5301000063', 63),
('10000000064', 'Kubilay', 'Acý', 'kubilay.aci@mail.com', '5301000064', 64),
('10000000065', 'Levent', 'Ekþi', 'levent.eksi@mail.com', '5301000065', 65),
('10000000066', 'Müge', 'Tuzlu', 'muge.tuzlu@mail.com', '5301000066', 66),
('10000000067', 'Nail', 'Kör', 'nail.kor@mail.com', '5301000067', 67),
('10000000068', 'Oya', 'Saðýr', 'oya.sagýr@mail.com', '5301000068', 68),
('10000000069', 'Ömer', 'Dilsiz', 'omer.dilsiz@mail.com', '5301000069', 69),
('10000000070', 'Recep', 'Topal', 'recep.topal@mail.com', '5301000070', 70),
('10000000071', 'Simge', 'Kel', 'simge.kel@mail.com', '5301000071', 71),
('10000000072', 'Taylan', 'Þiþman', 'taylan.sisman@mail.com', '5301000072', 72),
('10000000073', 'Ufuk', 'Zayýf', 'ufuk.zayýf@mail.com', '5301000073', 73),
('10000000074', 'Volkan', 'Kaba', 'volkan.kaba@mail.com', '5301000074', 74),
('10000000075', 'Yasemin', 'Ýnce', 'yasemin.ince@mail.com', '5301000075', 75),
('10000000076', 'Zafer', 'Genç', 'zafer.genc@mail.com', '5301000076', 76),
('10000000077', 'Alper', 'Yaþlý', 'alper.yasli@mail.com', '5301000077', 77),
('10000000078', 'Banu', 'Zengin', 'banu.zengin@mail.com', '5301000078', 78),
('10000000079', 'Cemil', 'Fakir', 'cemil.fakir@mail.com', '5301000079', 79),
('10000000080', 'Demet', 'Mutlu', 'demet.mutlu@mail.com', '5301000080', 80),
('10000000081', 'Eray', 'Üzgün', 'eray.uzgun@mail.com', '5301000081', 81),
('10000000082', 'Funda', 'Hýrslý', 'funda.hirsli@mail.com', '5301000082', 82),
('10000000083', 'Gökhan', 'Sakin', 'gokhan.sakin@mail.com', '5301000083', 83),
('10000000084', 'Hande', 'Heyecanlý', 'hande.heyecanli@mail.com', '5301000084', 84),
('10000000085', 'Ýlker', 'Kýzgýn', 'ilker.kizgin@mail.com', '5301000085', 85),
('10000000086', 'Jülide', 'Neþeli', 'julide.neseli@mail.com', '5301000086', 86),
('10000000087', 'Kaya', 'Düþünceli', 'kaya.dusunceli@mail.com', '5301000087', 87),
('10000000088', 'Leman', 'Þaþkýn', 'leman.saskin@mail.com', '5301000088', 88),
('10000000089', 'Musa', 'Yorgun', 'musa.yorgun@mail.com', '5301000089', 89),
('10000000090', 'Nergis', 'Dinç', 'nergis.dinc@mail.com', '5301000090', 90),
('10000000091', 'Okan', 'Zeki', 'okan.zeki@mail.com', '5301000091', 91),
('10000000092', 'Özlem', 'Aptal', 'ozlem.aptal@mail.com', '5301000092', 92),
('10000000093', 'Rüya', 'Cesur', 'ruya.cesur@mail.com', '5301000093', 93),
('10000000094', 'Salih', 'Korkak', 'salih.korkak@mail.com', '5301000094', 94),
('10000000095', 'Tuba', 'Dürüst', 'tuba.durust@mail.com', '5301000095', 95),
('10000000096', 'Ufuk', 'Yalancý', 'ufuk.yalanci@mail.com', '5301000096', 96),
('10000000097', 'Volkan', 'Gözlüklü', 'volkan.gozluklu@mail.com', '5301000097', 97),
('10000000098', 'Yeliz', 'Kývýrcýk', 'yeliz.kivircik@mail.com', '5301000098', 98),
('10000000099', 'Zafer', 'Düz', 'zafer.duz@mail.com', '5301000099', 99),
('10000000100', 'Arzu', 'Þýk', 'arzu.sik@mail.com', '5301000100', 100),
('10000000101', 'Bahar', 'Pasaklý', 'bahar.pasakli@mail.com', '5301000101', 101),
('10000000102', 'Cem', 'Bakýmlý', 'cem.bakimli@mail.com', '5301000102', 102),
('10000000103', 'Didem', 'Sakallý', 'didem.sakalli@mail.com', '5301000103', 103),
('10000000104', 'Eren', 'Býyýksýz', 'eren.biyiksiz@mail.com', '5301000104', 104),
('10000000105', 'Feride', 'Güzel', 'feride.guzel@mail.com', '5301000105', 105);

INSERT INTO KITAPLAR (isbn, baslik, sayfa_sayisi, yayin_tarihi, yayinevi_id) VALUES 
('9786053600010', 'Saatleri Ayarlama Enstitüsü', 350, '2020-01-01', 1),
('9786053600027', 'Fatih Harbiye', 280, '2019-05-15', 2),
('9786053600034', 'Ýnce Memed', 500, '2018-11-20', 3),
('9786053600041', 'Semerkant', 420, '2021-03-10', 4),
('9786053600058', 'Kuþ Uykusu', 380, '2017-09-01', 5),
('9786053600065', 'Kayýp Tanrýlar Ülkesi', 600, '2022-06-25', 1),
('9786053600072', 'Kör Baykuþ', 180, '2023-01-01', 2),
('9786053600089', 'Sefiller', 1400, '2015-04-12', 3),
('9786053600096', 'Yüzüklerin Efendisi', 1200, '2016-08-08', 4),
('9786053600102', 'Suç ve Ceza', 650, '2014-11-30', 5),
('9786053600119', 'Bir Ýdam Mahkumunun Son Günü', 150, '2021-02-05', 1),
('9786053600126', 'Yabancý', 160, '2019-07-22', 2),
('9786053600133', 'Dorian Gray’in Portresi', 250, '2018-09-10', 3),
('9786053600140', 'Sardalya Sokaðý', 220, '2020-11-03', 4),
('9786053600157', 'Simyacý', 200, '2017-04-18', 5),
('9786053600164', 'Notre Dame’ýn Kamburu', 480, '2022-12-01', 1),
('9786053600171', 'Beyaz Diþ', 300, '2023-03-15', 2),
('9786053600188', 'Goriot Baba', 320, '2015-06-07', 3),
('9786053600195', 'Jane Eyre', 550, '2016-10-19', 4),
('9786053600201', 'Anna Karenina', 860, '2014-05-25', 5),
('9786053600218', 'Madame Bovary', 400, '2021-08-05', 1),
('9786053600225', 'Don Kiþot', 980, '2019-11-11', 2),
('9786053600232', 'Vadideki Zambak', 360, '2018-02-28', 3),
('9786053600249', 'Gazap Üzümleri', 650, '2020-09-14', 4),
('9786053600256', 'Bülbülü Öldürmek', 310, '2017-06-01', 5),
('9786053600263', 'Dracula', 520, '2022-04-10', 1),
('9786053600270', 'Frankenstein', 280, '2023-07-07', 2),
('9786053600287', 'Cesur Yeni Dünya', 260, '2015-09-03', 3),
('9786053600294', 'Hayvan Çiftliði', 150, '2016-12-20', 4),
('9786053600300', '1984', 320, '2014-03-11', 5),
('9786053600317', 'Uçurtma Avcýsý', 380, '2021-01-28', 1),
('9786053600324', 'Bin Muhteþem Güneþ', 420, '2019-03-05', 2),
('9786053600331', 'Gönülçelen', 330, '2018-07-17', 3),
('9786053600348', 'Yüzyýllýk Yalnýzlýk', 480, '2020-04-29', 4),
('9786053600355', 'Kürk Mantolu Madonna', 160, '2017-10-02', 5),
('9786053600362', 'Kayýp Zamanýn Ýzinde', 3000, '2022-08-14', 1),
('9786053600379', 'Dönüþüm', 110, '2023-05-01', 2),
('9786053600386', 'Kafka Sahilde', 580, '2015-11-23', 3),
('9786053600393', 'Norveç Ormaný', 370, '2016-01-09', 4),
('9786053600409', 'Beyaz Geceler', 140, '2014-07-15', 5),
('9786053600416', 'Kumarbaz', 270, '2021-04-12', 1),
('9786053600423', 'Ecinniler', 720, '2019-09-01', 2),
('9786053600430', 'Karamazov Kardeþler', 1050, '2018-12-05', 3),
('9786053600447', 'Budala', 680, '2020-02-20', 4),
('9786053600454', 'Ezilenler', 450, '2017-08-25', 5),
('9786053600461', 'Genç Bir Doktorun Anýlarý', 200, '2022-10-05', 1),
('9786053600478', 'Müfettiþ', 180, '2023-09-17', 2),
('9786053600485', 'Ölü Canlar', 440, '2015-02-09', 3),
('9786053600492', 'Burun', 90, '2016-05-30', 4),
('9786053600508', 'Palto', 80, '2014-10-10', 5),
('9786053600515', 'Kayýp Cennet', 1200, '2021-06-20', 1),
('9786053600522', 'Ýlyada', 600, '2019-10-08', 2),
('9786053600539', 'Odysseia', 550, '2018-04-15', 3),
('9786053600546', 'Aeneis', 490, '2020-12-03', 4),
('9786053600553', 'Ýlahi Komedya', 620, '2017-01-29', 5),
('9786053600560', 'Faust', 500, '2022-03-08', 1),
('9786053600577', 'Hamlet', 280, '2023-04-20', 2),
('9786053600584', 'Macbeth', 250, '2015-08-16', 3),
('9786053600591', 'Othello', 310, '2016-11-04', 4),
('9786053600607', 'Romeo ve Juliet', 220, '2014-04-27', 5),
('9786053600614', 'Don Juan', 400, '2021-07-01', 1),
('9786053600621', 'Tartuffe', 130, '2019-12-19', 2),
('9786053600638', 'Cyrano de Bergerac', 350, '2018-06-11', 3),
('9786053600645', 'Küçük Kadýnlar', 460, '2020-10-06', 4),
('9786053600652', 'Gurur ve Önyargý', 410, '2017-03-24', 5),
('9786053600669', 'Uðultulu Tepeler', 430, '2022-01-29', 1),
('9786053600676', 'Deniz Feneri', 290, '2023-06-10', 2),
('9786053600683', 'Mrs. Dalloway', 270, '2015-05-18', 3),
('9786053600690', 'Gece Yarýsý Çocuklarý', 640, '2016-09-07', 4),
('9786053600706', 'Teneke Trampet', 680, '2014-12-14', 5),
('9786053600713', 'Guguk Kuþu', 410, '2021-05-03', 1),
('9786053600720', 'Otomatik Portakal', 250, '2019-08-28', 2),
('9786053600737', 'Cesaretin Kitabý', 300, '2018-03-01', 3),
('9786053600744', 'Öfke', 180, '2020-07-16', 4),
('9786053600751', 'Veba', 270, '2017-11-21', 5),
('9786053600768', 'Dava', 240, '2022-02-15', 1),
('9786053600775', 'Þato', 340, '2023-08-01', 2),
('9786053600782', 'Ateþ Yakmak', 120, '2015-01-05', 3),
('9786053600799', 'Martin Eden', 450, '2016-03-17', 4),
('9786053600805', 'Demir Ökçe', 360, '2014-09-29', 5),
('9786053600812', 'Vahþetin Çaðrýsý', 190, '2021-03-09', 1),
('9786053600829', 'Beyaz Adam', 270, '2019-06-25', 2),
('9786053600836', 'Küçük Deniz Kýzý', 80, '2018-10-04', 3),
('9786053600843', 'Çirkin Ördek Yavrusu', 70, '2020-11-12', 4),
('9786053600850', 'Parmak Kýz', 60, '2017-05-07', 5),
('9786053600867', 'Kibritçi Kýz', 90, '2022-09-01', 1),
('9786053600874', 'Karlý Kraliçe', 110, '2023-11-19', 2),
('9786053600881', 'Kýrmýzý Baþlýklý Kýz', 50, '2015-10-28', 3),
('9786053600898', 'Uyuyan Güzel', 55, '2016-04-02', 4),
('9786053600904', 'Külkedisi', 65, '2014-06-15', 5),
('9786053600911', 'Hansel ve Gretel', 75, '2021-09-08', 1),
('9786053600928', 'Rapunzel', 95, '2019-01-27', 2),
('9786053600935', 'Pamuk Prenses', 85, '2018-08-14', 3),
('9786053600942', 'Kurþun Asker', 100, '2020-03-22', 4),
('9786053600959', 'Ali Baba ve Kýrk Haramiler', 150, '2017-07-13', 5),
('9786053600966', 'Aladdin’in Sihirli Lambasý', 140, '2022-05-09', 1),
('9786053600973', 'Sindbad', 130, '2023-02-28', 2),
('9786053600980', 'Týlsýmlý Yüzük', 160, '2015-12-05', 3),
('9786053600997', 'Ateþ Kuþu', 180, '2016-06-21', 4),
('9786053601000', 'Zümrüd-ü Anka', 200, '2014-08-01', 5);

INSERT INTO KITAP_YAZAR (isbn, yazar_id) VALUES 
('9786053600010', 1), ('9786053600027', 2), ('9786053600034', 3), ('9786053600041', 4), ('9786053600058', 9),
('9786053600065', 4), ('9786053600072', 2), ('9786053600089', 8), ('9786053600096', 6), ('9786053600102', 8),
('9786053600119', 8), ('9786053600126', 4), ('9786053600133', 5), ('9786053600140', 3), ('9786053600157', 10),
('9786053600164', 8), ('9786053600171', 5), ('9786053600188', 8), ('9786053600195', 9), ('9786053600201', 7),
('9786053600218', 10), ('9786053600225', 1), ('9786053600232', 2), ('9786053600249', 3), ('9786053600256', 10),
('9786053600263', 7), ('9786053600270', 5), ('9786053600287', 4), ('9786053600294', 7), ('9786053600300', 7),
('9786053600317', 4), ('9786053600324', 4), ('9786053600331', 8), ('9786053600348', 4), ('9786053600355', 2),
('9786053600362', 1), ('9786053600379', 2), ('9786053600386', 4), ('9786053600393', 4), ('9786053600409', 8),
('9786053600416', 8), ('9786053600423', 8), ('9786053600430', 8), ('9786053600447', 8), ('9786053600454', 8),
('9786053600461', 7), ('9786053600478', 7), ('9786053600485', 7), ('9786053600492', 7), ('9786053600508', 7),
('9786053600515', 5), ('9786053600522', 4), ('9786053600539', 4), ('9786053600546', 1), ('9786053600553', 2),
('9786053600560', 3), ('9786053600577', 6), ('9786053600584', 6), ('9786053600591', 6), ('9786053600607', 6),
('9786053600614', 5), ('9786053600621', 4), ('9786053600638', 3), ('9786053600645', 2), ('9786053600652', 1),
('9786053600669', 9), ('9786053600676', 9), ('9786053600683', 9), ('9786053600690', 4), ('9786053600706', 7),
('9786053600713', 3), ('9786053600720', 7), ('9786053600737', 5), ('9786053600744', 9), ('9786053600751', 4),
('9786053600768', 4), ('9786053600775', 4), ('9786053600782', 3), ('9786053600799', 3), ('9786053600805', 3),
('9786053600812', 3), ('9786053600829', 3), ('9786053600836', 3), ('9786053600843', 3), ('9786053600850', 3),
('9786053600867', 3), ('9786053600874', 3), ('9786053600881', 3), ('9786053600898', 3), ('9786053600904', 3),
('9786053600911', 3), ('9786053600928', 3), ('9786053600935', 3), ('9786053600942', 3), ('9786053600959', 3),
('9786053600966', 3), ('9786053600973', 3), ('9786053600980', 3), ('9786053600997', 3), ('9786053601000', 3);

INSERT INTO KITAP_KATEGORI (isbn, kategori_id) VALUES 
('9786053600010', 1), ('9786053600027', 1), ('9786053600034', 1), ('9786053600041', 4), ('9786053600058', 1),
('9786053600065', 4), ('9786053600072', 1), ('9786053600089', 1), ('9786053600096', 2), ('9786053600102', 1),
('9786053600119', 1), ('9786053600126', 1), ('9786053600133', 1), ('9786053600140', 1), ('9786053600157', 5),
('9786053600164', 1), ('9786053600171', 1), ('9786053600188', 1), ('9786053600195', 1), ('9786053600201', 1),
('9786053600218', 1), ('9786053600225', 1), ('9786053600232', 1), ('9786053600249', 1), ('9786053600256', 1),
('9786053600263', 2), ('9786053600270', 2), ('9786053600287', 2), ('9786053600294', 5), ('9786053600300', 5),
('9786053600317', 4), ('9786053600324', 4), ('9786053600331', 1), ('9786053600348', 2), ('9786053600355', 1),
('9786053600362', 1), ('9786053600379', 1), ('9786053600386', 2), ('9786053600393', 1), ('9786053600409', 1),
('9786053600416', 1), ('9786053600423', 1), ('9786053600430', 1), ('9786053600447', 1), ('9786053600454', 1),
('9786053600461', 3), ('9786053600478', 3), ('9786053600485', 3), ('9786053600492', 3), ('9786053600508', 3),
('9786053600515', 2), ('9786053600522', 4), ('9786053600539', 4), ('9786053600546', 4), ('9786053600553', 4),
('9786053600560', 1), ('9786053600577', 1), ('9786053600584', 1), ('9786053600591', 1), ('9786053600607', 1),
('9786053600614', 1), ('9786053600621', 1), ('9786053600638', 1), ('9786053600645', 1), ('9786053600652', 1),
('9786053600669', 1), ('9786053600676', 5), ('9786053600683', 5), ('9786053600690', 4), ('9786053600706', 4),
('9786053600713', 3), ('9786053600720', 3), ('9786053600737', 5), ('9786053600744', 3), ('9786053600751', 4),
('9786053600768', 1), ('9786053600775', 1), ('9786053600782', 1), ('9786053600799', 1), ('9786053600805', 1),
('9786053600812', 1), ('9786053600829', 1), ('9786053600836', 2), ('9786053600843', 2), ('9786053600850', 2),
('9786053600867', 2), ('9786053600874', 2), ('9786053600881', 2), ('9786053600898', 2), ('9786053600904', 2),
('9786053600911', 2), ('9786053600928', 2), ('9786053600935', 2), ('9786053600942', 2), ('9786053600959', 2),
('9786053600966', 2), ('9786053600973', 2), ('9786053600980', 2), ('9786053600997', 2), ('9786053601000', 2),
('9786053600041', 5), ('9786053600089', 5), ('9786053600102', 5), ('9786053600256', 3), ('9786053600300', 3),
('9786053600614', 5), ('9786053600751', 5), ('9786053600805', 3), ('9786053600904', 3), ('9786053600997', 3);

INSERT INTO ODUNC_ISLEMELRI (uye_tc_no, isbn, odunc_tarihi, teslim_tarihi) VALUES 
('10000000006', '9786053600010', '2023-10-01', '2023-10-15'),
('10000000007', '9786053600034', '2023-10-10', NULL), 
('10000000008', '9786053600096', '2023-10-05', '2023-10-25'),
('10000000009', '9786053600058', '2023-10-20', NULL), 
('10000000010', '9786053600072', '2023-10-18', NULL),
('10000000011', '9786053600102', '2023-11-01', '2023-11-15'),
('10000000012', '9786053600126', '2023-11-05', NULL), 
('10000000013', '9786053600140', '2023-11-10', '2023-11-20'),
('10000000014', '9786053600164', '2023-11-15', NULL), 
('10000000015', '9786053600188', '2023-11-20', NULL),
('10000000016', '9786053600201', '2023-12-01', '2023-12-10'),
('10000000017', '9786053600225', '2023-12-05', NULL), 
('10000000018', '9786053600249', '2023-12-10', '2023-12-20'),
('10000000019', '9786053600263', '2023-12-15', NULL), 
('10000000020', '9786053600287', '2023-12-20', NULL),
('10000000021', '9786053600300', '2024-01-01', '2024-01-15'),
('10000000022', '9786053600324', '2024-01-05', NULL), 
('10000000023', '9786053600348', '2024-01-10', '2024-01-20'),
('10000000024', '9786053600362', '2024-01-15', NULL), 
('10000000025', '9786053600386', '2024-01-20', NULL),
('10000000026', '9786053600409', '2024-02-01', '2024-02-15'),
('10000000027', '9786053600423', '2024-02-05', NULL), 
('10000000028', '9786053600447', '2024-02-10', '2024-02-20'),
('10000000029', '9786053600461', '2024-02-15', NULL), 
('10000000030', '9786053600485', '2024-02-20', NULL),
('10000000031', '9786053600508', '2024-03-01', '2024-03-15'),
('10000000032', '9786053600522', '2024-03-05', NULL), 
('10000000033', '9786053600546', '2024-03-10', '2024-03-20'),
('10000000034', '9786053600560', '2024-03-15', NULL), 
('10000000035', '9786053600584', '2024-03-20', NULL),
('10000000036', '9786053600607', '2024-04-01', '2024-04-15'),
('10000000037', '9786053600621', '2024-04-05', NULL), 
('10000000038', '9786053600645', '2024-04-10', '2024-04-20'),
('10000000039', '9786053600669', '2024-04-15', NULL), 
('10000000040', '9786053600683', '2024-04-20', NULL),
('10000000041', '9786053600706', '2024-05-01', '2024-05-15'),
('10000000042', '9786053600720', '2024-05-05', NULL), 
('10000000043', '9786053600744', '2024-05-10', '2024-05-20'),
('10000000044', '9786053600768', '2024-05-15', NULL), 
('10000000045', '9786053600782', '2024-05-20', NULL),
('10000000046', '9786053600805', '2024-06-01', '2024-06-15'),
('10000000047', '9786053600829', '2024-06-05', NULL), 
('10000000048', '9786053600843', '2024-06-10', '2024-06-20'),
('10000000049', '9786053600867', '2024-06-15', NULL), 
('10000000050', '9786053600881', '2024-06-20', NULL);

/* Bu kütüphane veri tabanýna bir kitaptan birden fazla tane olabileceði için 
kopyalar tablosu oluþturacaðým. Bunun için var olan bazý foreign key'i
silmeli, tanýmlanan diðer deðiþkeni yerine yazmalýyým */

USE Kutuphane_veritabani;
GO

CREATE TABLE KOPYALAR (
	kopya_id INT PRIMARY KEY IDENTITY(1,1),
	isbn CHAR(13) NOT NULL,
	raf_konumu NVARCHAR(50), --Fiziksel envanter bilgileri

	CONSTRAINT FK_Kopya_kitap
		FOREIGN KEY (isbn) REFERENCES KITAPLAR(isbn)
		ON DELETE CASCADE -- Kitap silinirse kopyalarý da silinir.
);

USE Kutuphane_veritabani;
GO

-- Eski FK'yý kaldýrma (Bu olmazsa sonraki adýmlar da olmaz)
IF EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_OI_Kitap')
    ALTER TABLE ODUNC_ISLEMELRI
        DROP CONSTRAINT FK_OI_Kitap;
GO

-- Eðer eski 'isbn' sütunu duruyorsa, onu da silmeliyiz. 
-- (Bu adým eski denemenizden sonraki ilk hatayý verirse, bu satýrý silin ve devam edin.)
IF EXISTS (SELECT * FROM sys.columns WHERE Name = N'isbn' AND Object_ID = Object_ID(N'ODUNC_ISLEMLERI'))
    ALTER TABLE ODUNC_ISLEMELRI
        DROP COLUMN isbn;
GO

-- Yeni 'kopya_id' sütununu geçici olarak NULL kabul edecek þekilde ekle
ALTER TABLE ODUNC_ISLEMELRI
    ADD kopya_id INT NULL; 
GO

-- Tüm eski ödünç iþlemlerini temizle (Bu veri artýk anlamsýzdýr)
DELETE FROM ODUNC_ISLEMELRI;
GO

-- Sütunu NOT NULL yapma
ALTER TABLE ODUNC_ISLEMELRI
    ALTER COLUMN kopya_id INT NOT NULL;
GO

-- Yeni FK'yý KOPYALAR tablosuna baþarýyla baðlama
ALTER TABLE ODUNC_ISLEMELRI
    ADD CONSTRAINT FK_OI_Kopya
    FOREIGN KEY (kopya_id) REFERENCES KOPYALAR(kopya_id);
GO



--Birkaç kopya ekleyelim.

INSERT INTO KOPYALAR (isbn, raf_konumu) VALUES 
-- Kitap 1: Saatleri Ayarlama Enstitüsü (3 Kopya)
('9786053600010', 'A-01-01'), 
('9786053600010', 'A-01-02'), 
('9786053600010', 'A-01-03'), 

-- Kitap 2: Fatih Harbiye (2 Kopya)
('9786053600027', 'B-02-01'), 
('9786053600027', 'B-02-02'), 

-- Kitap 3: Ýnce Memed (5 Kopya)
('9786053600034', 'C-03-01'),
('9786053600034', 'C-03-02'),
('9786053600034', 'C-03-03'),
('9786053600034', 'C-03-04'),
('9786053600034', 'C-03-05'),

-- Kitap 4: Semerkant (4 Kopya)
('9786053600041', 'D-04-01'),
('9786053600041', 'D-04-02'),
('9786053600041', 'D-04-03'),
('9786053600041', 'D-04-04'),

-- Kitap 5: Kuþ Uykusu (3 Kopya)
('9786053600058', 'E-05-01'),
('9786053600058', 'E-05-02'),
('9786053600058', 'E-05-03');

/* komutlar çalýþtý, sorun yok gözüküyor. Þimdi bir kitabýn
kaç kopyasý var diye bir sorgu yazalým bakalým çalýþýyor mu.*/

SELECT
    COUNT(KOP.kopya_id) AS ToplamKopyaSayisi
FROM
    KOPYALAR KOP  -- KOPYALAR tablosu (KOP takma adý)
INNER JOIN
    KITAPLAR KITAP ON KOP.isbn = KITAP.isbn -- KITAPLAR tablosu (KITAP takma adý)
WHERE
    KITAP.baslik = 'Saatleri Ayarlama Enstitüsü'; -- Kitap ismine göre filtreleme

SELECT baslik FROM KITAPLAR WHERE baslik LIKE 'Saatleri%';