USE [CampusEventDesk_Opdracht6];
GO

-- Aanmeldingen en  betalingen ervan.
CREATE OR ALTER VIEW dbo.vw_AanmeldingBetaling
AS
SELECT AM.aanmeldingId, AM.persoonId, AM.activiteitId, AM.deelnamevormId, AM.aanmelddatum, AM.status, AM.reserveringVervaltOp, B.betalingId, B.betaalstatus
FROM dbo.Aanmelding AM
LEFT JOIN dbo.Betaling B
ON AM.aanmeldingId = B.aanmeldingId;
GO

-- Controle view
SELECT *
FROM dbo.vw_AanmeldingBetaling
ORDER BY aanmeldingId;
GO
