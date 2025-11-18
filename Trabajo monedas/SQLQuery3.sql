USE Monedas;
GO

SELECT 'Moneda' AS Tabla, COUNT(*) AS Filas FROM Moneda
UNION ALL
SELECT 'Pais', COUNT(*) AS Filas FROM Pais
UNION ALL
SELECT 'CambioMoneda', COUNT(*) AS Filas FROM CambioMoneda;
