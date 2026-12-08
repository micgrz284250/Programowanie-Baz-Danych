SELECT DISTINCT
    K1.PSEUDO,
    K1.NR_BANDY,
    W.GATUNEK
FROM KOCURY K1
JOIN WROGOWIE_KOCUROW WG ON K1.PSEUDO = WG.PSEUDO
JOIN WROGOWIE W ON WG.IMIE_WROGA = W.IMIE_WROGA
WHERE NOT EXISTS(SELECT
                     K2.PSEUDO
                 FROM KOCURY K2
                 JOIN WROGOWIE_KOCUROW WG2 ON K2.PSEUDO = WG2.PSEUDO
                 JOIN WROGOWIE W2 ON WG2.IMIE_WROGA = W2.IMIE_WROGA
                 WHERE K1.NR_BANDY = K2.NR_BANDY AND
                       W.GATUNEK = W2.GATUNEK AND
                       K1.PSEUDO != K2.PSEUDO);

SELECT
    CONNECT_BY_ROOT K.PSEUDO AS "korzen",
    COUNT(*) AS "liczba kotow",
    SUM(PRZYDZIAL_MYSZY + COALESCE(MYSZY_EXTRA, 0)) AS "przydzial myszy"
FROM KOCURY K
CONNECT BY PRIOR PSEUDO = SZEF
GROUP BY CONNECT_BY_ROOT K.PSEUDO
HAVING COUNT(*) >= 2 AND
       SUM(PRZYDZIAL_MYSZY + COALESCE(MYSZY_EXTRA, 0)) >=200;

WITH Koty_ze_srednia AS (
    SELECT
        nr_bandy,
        pseudo,
        COALESCE(przydzial_myszy, 0) + COALESCE(myszy_extra, 0) AS calkowity,
        AVG(COALESCE(przydzial_myszy, 0) + COALESCE(myszy_extra, 0))
            OVER (PARTITION BY plec, funkcja) AS srednia_grupy
    FROM Kocury
)
SELECT b.nr_bandy, b.nazwa
FROM Bandy b
JOIN Koty_ze_srednia k ON b.nr_bandy = k.nr_bandy
WHERE k.calkowity > k.srednia_grupy
GROUP BY b.nr_bandy, b.nazwa
HAVING COUNT(k.pseudo) >= 2;