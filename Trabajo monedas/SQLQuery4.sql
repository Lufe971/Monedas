USE Monedas;
GO
WITH CTE_Paises AS (
    SELECT m.Id, COUNT(p.Id) AS TotalPaises
    FROM Moneda m
    LEFT JOIN Pais p ON m.Id = p.IdMoneda
    GROUP BY m.Id
),
CTE_UltimaFecha AS (
    SELECT IdMoneda, MAX(Fecha) AS UltimaFecha
    FROM CambioMoneda
    GROUP BY IdMoneda
),
CTE_UltimoValor AS (
    SELECT cm.IdMoneda, cm.Cambio AS UltimoCambio
    FROM CambioMoneda cm
    INNER JOIN CTE_UltimaFecha uf
        ON cm.IdMoneda = uf.IdMoneda
       AND cm.Fecha = uf.UltimaFecha
),
CTE_Prom30Dias AS (
    SELECT cm.IdMoneda,
           AVG(cm.Cambio) AS Promedio30Dias
    FROM CambioMoneda cm
    INNER JOIN CTE_UltimaFecha uf
        ON cm.IdMoneda = uf.IdMoneda
       AND cm.Fecha >= DATEADD(DAY, -30, uf.UltimaFecha)
    GROUP BY cm.IdMoneda
),
CTE_Volatilidad AS (
    SELECT IdMoneda,
        CASE
            WHEN (MAX(Cambio) - MIN(Cambio)) <= 0.20 THEN 'Estable'
            WHEN (MAX(Cambio) - MIN(Cambio)) <= 0.50 THEN 'Media'
            ELSE 'Alta'
        END AS Volatilidad
    FROM CambioMoneda
    GROUP BY IdMoneda
),
CTE_Final AS (
    SELECT m.Id, m.Moneda, m.Sigla,
           p.TotalPaises, uf.UltimaFecha, uv.UltimoCambio,
           pr.Promedio30Dias, v.Volatilidad
    FROM Moneda m
    LEFT JOIN CTE_Paises p ON m.Id = p.Id
    LEFT JOIN CTE_UltimaFecha uf ON m.Id = uf.IdMoneda
    LEFT JOIN CTE_UltimoValor uv ON m.Id = uv.IdMoneda
    LEFT JOIN CTE_Prom30Dias pr ON m.Id = pr.IdMoneda
    LEFT JOIN CTE_Volatilidad v ON m.Id = v.IdMoneda
)
SELECT *, 
       RANK() OVER (ORDER BY COALESCE(TotalPaises,0) DESC) AS RankingUso
FROM CTE_Final
ORDER BY RankingUso;
