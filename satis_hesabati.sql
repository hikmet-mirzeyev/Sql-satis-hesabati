--Dataset: Northwind Database (SQLite) 
-- GƏLİR DÜSTURU (bütün sorğularda eyni): Gəlir = Quantity * UnitPrice * (1 - Discount)

-- Hissə 2
-- Aylıq satış hesabatı: sifariş sayı, ümumi gəlir, ortalama sifariş dəyəri (xronoloji)
SELECT strftime('%Y-%m', o.OrderDate) AS il_ay, 
	COUNT(DISTINCT o.OrderID) AS sifaris_sayi, 
	ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS umumi_gelir, 
	ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) / COUNT(DISTINCT o.OrderID), 2) AS ortalama_sifaris_deyeri
FROM Orders o
JOIN "Order Details" od ON o.OrderID = od.OrderID
GROUP BY il_ay
ORDER BY il_ay ASC;

-- Ən yüksək gəlirli 3 ay
SELECT strftime('%Y-%m', o.OrderDate) AS il_ay, 
	COUNT(DISTINCT o.OrderID) AS sifaris_sayi, 
	ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS umumi_gelir
FROM Orders o
JOIN "Order Details" od ON o.OrderID = od.OrderID
GROUP BY il_ay
ORDER BY umumi_gelir DESC
LIMIT 3;

-- Hisssə 3
-- Müştəri seqmentasiyası: seqment üzrə müştəri sayı, gəlir, faiz payı
WITH musteri_xerci AS ( 
	SELECT c.CustomerID, 
		SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS umumi_xerc 
	FROM Customers c 
	JOIN Orders o ON o.CustomerID = c.CustomerID 
	JOIN "Order Details" od ON od.OrderID = o.OrderID 
	GROUP BY c.CustomerID ),
seqmentler AS ( 
	SELECT CustomerID, umumi_xerc, 
		CASE 
			WHEN umumi_xerc >= 5000000 THEN 'Premium' 
			WHEN umumi_xerc >= 4600000 THEN 'Standard' 
			ELSE 'Low' 
		END AS seqment 
	FROM musteri_xerci)
SELECT seqment, 
	COUNT(*) AS musteri_sayi, 
	ROUND(SUM(umumi_xerc), 2) AS umumi_gelir, 
	ROUND(100.0 * SUM(umumi_xerc) / (SELECT SUM(umumi_xerc) FROM seqmentler), 2) AS gelir_payi_faiz
FROM seqmentler
GROUP BY seqment
ORDER BY umumi_gelir DESC;
-- nəticəyə baxanda standart 45 premium 23 və Low 25-dir. ümumi olaraq götürsək faiznən standart ümumi nəticənin yarısıdır. 
-- Digərləri 25 faizini təşkil edir. Buna görə 25/50/25  paylanmanı seçmək olar.

-- Məhsul qiymət qrupları üzrə satış müqayisəsi
SELECT CASE 
			WHEN p.UnitPrice >= 30 THEN 'Baha' 
			WHEN p.UnitPrice >= 15 THEN 'Orta' 
			ELSE 'Ucuz' 
		END AS qiymet_qrupu, 
		COUNT(DISTINCT p.ProductID) AS mehsul_sayi, 
		SUM(od.Quantity) AS satis_miqdari, 
		ROUND(1.0 * SUM(od.Quantity) / COUNT(DISTINCT p.ProductID), 0) AS mehsul_basina_miqdar, 
		ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS umumi_gelir, 
		ROUND(100.0 * SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) / (SELECT SUM(Quantity * UnitPrice * (1 - Discount)) FROM "Order Details"), 2) AS gelir_payi_faiz
FROM Products p
JOIN "Order Details" od ON od.ProductID = p.ProductID
GROUP BY qiymet_qrupu
ORDER BY CASE qiymet_qrupu 
			WHEN 'Ucuz' THEN 1 
			WHEN 'Orta' THEN 2 
			WHEN 'Baha' THEN 3 
		END;
	
-- Hissə 3
-- WHERE ilə HAVING-in fərqi: 	WHERE qruplaşdırmadan əvvəl fərdi sətirləri, 
-- 								HAVING isə GROUP BY ilə qruplaşdırılmış məlumatları filtrləyir.

-- Ümumi ortalama sifariş dəyəri: 27 538.79
SELECT ROUND(SUM(Quantity * UnitPrice * (1 - Discount)) / COUNT(DISTINCT OrderID), 2)
FROM "Order Details";

SELECT c.CustomerID, c.CompanyName, 
	COUNT(DISTINCT o.OrderID) AS sifaris_sayi, 
	ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) / COUNT(DISTINCT o.OrderID), 2) AS ortalama_sifaris_deyeri
FROM Customers c
JOIN Orders o ON o.CustomerID = c.CustomerID
JOIN "Order Details" od ON od.OrderID = o.OrderID
GROUP BY c.CustomerID, c.CompanyName
HAVING COUNT(DISTINCT o.OrderID) >= 10 
	AND SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) / COUNT(DISTINCT o.OrderID) < (SELECT SUM(Quantity * UnitPrice * (1 - Discount)) / COUNT(DISTINCT OrderID) 
		FROM "Order Details")
ORDER BY ortalama_sifaris_deyeri ASC;

-- Ən azı 5 fərqli məhsulu olan və gəliri 50 000 000-u keçən kateqoriyalar
SELECT cat.CategoryName, 
		COUNT(DISTINCT p.ProductID) AS mehsul_sayi, 
		ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS umumi_gelir
FROM Categories cat
JOIN Products p ON p.CategoryID = cat.CategoryID
JOIN "Order Details" od ON od.ProductID = p.ProductID
GROUP BY cat.CategoryID, cat.CategoryName
HAVING COUNT(DISTINCT p.ProductID) >= 5 
	AND SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) > 50000000
ORDER BY umumi_gelir DESC;

-- Hissə 5
-- Ortalamadan yuxarı sifarişlər
WITH sifaris_deyerleri AS ( 
	SELECT OrderID, 
		SUM(Quantity * UnitPrice * (1 - Discount)) AS sifaris_deyeri 
	FROM "Order Details" 
	GROUP BY OrderID)
SELECT sd.OrderID, c.CompanyName, o.OrderDate, 
	ROUND(sd.sifaris_deyeri, 2) AS sifaris_deyeri
FROM sifaris_deyerleri sd
JOIN Orders o ON o.OrderID = sd.OrderID
JOIN Customers c ON c.CustomerID = o.CustomerID
WHERE sd.sifaris_deyeri > (SELECT AVG(sifaris_deyeri) FROM sifaris_deyerleri)
ORDER BY sd.sifaris_deyeri DESC;

-- Heç vaxt sifariş verməyən müştərilər:
-- 1. LEFT JOIN + IS NULL
SELECT c.CustomerID, c.CompanyName
FROM Customers c
LEFT JOIN Orders o ON o.CustomerID = c.CustomerID
WHERE o.OrderID IS NULL;

-- 2. NOT IN
SELECT CustomerID, CompanyName
FROM Customers
WHERE CustomerID NOT IN (SELECT CustomerID FROM Orders);

-- nəticələr hər iksində null qaytardı. Yəni hər müştərinin ən azı 1 sifarişi var. Üsula gəlincə left koin daha yaxşıdır 
-- bütün uyğunluqları yoxluyur. Not Null isə uyğunluq tapan kimi dayanır bütün sətirlərə baxamaya bilər.


-- Hər kateqoriyanın ən bahalı məhsulu (korrelyasiyalı subquery ilə).
SELECT cat.CategoryName, p.ProductName, p.UnitPrice
FROM Products p
JOIN Categories cat ON cat.CategoryID = p.CategoryID
WHERE p.UnitPrice = ( 
	SELECT MAX(p2.UnitPrice) 
	FROM Products p2 
	WHERE p2.CategoryID = p.CategoryID
)
ORDER BY p.UnitPrice DESC;


-- HİSSƏ 6

-- TAPINTI 1: Bütün müştərilər təxminən eyni qədər pul xərcləyir
--   Rəqəm:   Ən çox xərcləyən müştərilər (23 nəfər) gəlirin 28%-ni verir.
--            Ən az xərcləyənlər (25 nəfər) isə 24%-ni verir. Fərq çox kiçikdir.
--   İzah:    Şirkət bir-iki böyük müştəridən asılı deyil.
--            Bir müştəri getsə, şirkət çox pul itirməz.
--   Tövsiyə: Orta səviyyəli 45 müştəriyə endirim və bonus təklif edib
--            onları daha çox alış etməyə həvəsləndirmək.

-- TAPINTI 2: Pulun çoxunu bahalı məhsullar gətirir
--   Rəqəm:   Bahalı məhsullar (30$ və yuxarı) bütün məhsulların üçdə biridir,
--            amma gəlirin 64%-ni gətirir. Ucuz məhsullar isə cəmi 11% gətirir.
--   İzah:    Bahalı məhsullar ucuzlar qədər çox satılır.
--            Yəni müştərilər qiymətə görə almaqdan imtina etmir.
--   Tövsiyə: Bahalı məhsulların anbarda həmişə olmasına diqqət etmək.
--            Onlar bitsə, şirkət ən çox pulu itirər.

-- TAPINTI 3: Ən çox alış edən müştərilər kiçik sifarişlər verir
--   Rəqəm:   93 müştəridən 51-nin orta sifarişi şirkətin ortalamasından (27 539$) azdır.
--            Ən çox sifariş verən SAVEA (190 sifariş) ən kiçik sifarişləri verir.
--   İzah:    Bu müştərilər tez-tez gəlir, amma hər dəfə az alır.
--            Hər dəfə bir az çox alsalar, şirkət əlavə ~8.7 milyon $ qazanar.
--   Tövsiyə: Böyük sifarişlərə endirim, pulsuz çatdırılma və ya
--            məhsul paketləri təklif etmək.
