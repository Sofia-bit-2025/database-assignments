-- Controle voor en na COMMIT en ROLLBACK

USE [CampusEventDesk_Opdracht5];
GO

SELECT AM.aanmeldingId, AM.status, B.betalingId, B.betaalstatus
FROM Aanmelding AM
LEFT JOIN Betaling B
ON AM.aanmeldingId = B.aanmeldingId
WHERE AM.aanmeldingId IN ('AM012', 'AM016', 'AM019')
ORDER BY AM.aanmeldingId;
GO
