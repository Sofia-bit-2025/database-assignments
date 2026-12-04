-- Controle transactie Opdracht 5.
--  voor en na COMMIT en ROLLBACK tests.

USE [CampusEventDesk_Opdracht5];
GO

-- Controle aanmeldingen

SELECT *
FROM dbo.Aanmelding
WHERE persoonId = 'P006'
   OR aanmeldingId = 'AM019'
ORDER BY aanmeldingId;

-- Controle betalingen

SELECT *
FROM dbo.Betaling
WHERE betalingId IN ('B008', 'B010', 'B012')
   OR aanmeldingId = 'AM019'
ORDER BY betalingId;

-- Controle recordaantallen

SELECT COUNT(*) AS aantalAanmeldingen
FROM dbo.Aanmelding;

SELECT COUNT(*) AS aantalBetalingen
FROM dbo.Betaling;

SELECT SUM(rows) AS totaalAantalRecords
FROM sys.partitions
WHERE object_id IN (SELECT object_id FROM sys.tables)
  AND index_id IN (0, 1);

-- Controle gegevensintegriteit

DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;

GO
