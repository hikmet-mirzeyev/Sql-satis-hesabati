# SQL Satış Hesabatı: Northwind

**Müəllif:** Hikmət Mirzəyev

DA-032 tapşırığı: Northwind satış verilənlər bazasından idarəetmə iclası üçün
SQL sorğuları ilə tam satış hesabatının hazırlanması.

## Data
- [Northwind SQLite verilənlər bazası (jpwhite3)](https://github.com/jpwhite3/northwind-SQLite3)
- 93 müştəri, 16 282 sifariş, 609 283 sifariş sətri (2012–2023)

## Alətlər
- SQLite, DB Browser for SQLite

## Gəlir düsturu
`Quantity × UnitPrice × (1 − Discount)`. Bütün sorğularda eyni düstur istifadə olunub.

## Hesabatın hissələri
| Hissə | Mövzu |
|---|---|
| 2 | Aylıq satış hesabatı, ən gəlirli 3 ay |
| 3 | CASE ilə müştəri seqmentasiyası və məhsul qiymət qrupları |
| 4 | HAVING ilə filtrləmə |
| 5 | Alt sorğular (o cümlədən korrelyasiyalı alt sorğu) |
| 6 | Tapıntılar və tövsiyələr |

## Əsas tapıntılar
1. **Gəlir müştərilər arasında bərabər paylanıb.** Premium müştərilər (24.7%) gəlirin 27.6%-ni verir. Şirkət bir neçə böyük müştəridən asılı deyil. Böyümə imkanı Standard müştəriləri Premium səviyyəsinə qaldırmaqdadır.
2. **Bahalı məhsullar gəlirin 63.7%-ni gətirir.** Onlar bütün məhsulların yalnız 32%-idir. Qiymət satış həcminə təsir etmir. Bahalı məhsulların stoku prioritet olaraq izlənilməlidir.
3. **Ən aktiv müştərilər ən kiçik sifarişləri verir.** 51 müştərinin ortalama sifariş dəyəri ümumi ortalamadan aşağıdır. Onların səbəti ortalama səviyyəyə qalxsa, əlavə ~8.7 mln gəlir əldə olunar.

## Data keyfiyyəti haqqında qeyd
Paylanmalar qeyri-adi dərəcədə bərabərdir və sifariş verməyən müştəri yoxdur. Bu, bazanın süni yolla genişləndirildiyini göstərə bilər.
