-- Controle voor en na COMMIT en ROLLBACK

USE [CampusEventDesk_Opdracht5];
GO

-- Controle aanmeldingen
SELECT *
FROM Aanmelding
WHERE persoonId = 'P006'
OR aanmeldingId = 'AM019'
ORDER BY aanmeldingId;

-- Controle betalingen
SELECT *
FROM Betaling
WHERE betalingId IN ('B008', 'B010', 'B012')
OR aanmeldingId = 'AM019'
ORDER BY betalingId;

-- Controle transactieresultaat
SELECT AM.aanmeldingId, AM.status, B.betalingId, B.betaalstatus
FROM Aanmelding AM
LEFT JOIN Betaling B
ON AM.aanmeldingId = B.aanmeldingId
WHERE AM.aanmeldingId IN ('AM012', 'AM016', 'AM019')
ORDER BY AM.aanmeldingId;

-- Controle recordaantallen en openstaande transacties
SELECT (SELECT COUNT(*) FROM Aanmelding) AS aantalAanmeldingen,
       (SELECT COUNT(*) FROM Betaling) AS aantalBetalingen,
       @@TRANCOUNT AS openstaandeTransacties;

-- Totaal aantal records
SELECT SUM(rows) AS totaalAantalRecords
FROM sys.partitions
WHERE object_id IN (SELECT object_id FROM sys.tables)
AND index_id IN (0, 1);

-- Controle gegevensintegriteit
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;

GO
