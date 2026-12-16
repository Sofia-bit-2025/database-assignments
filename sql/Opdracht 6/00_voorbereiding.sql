USE [CampusEventDesk_Opdracht6];
GO

SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET IMPLICIT_TRANSACTIONS OFF;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- 1 Activiteitsvorm aangevuld
    IF NOT EXISTS (SELECT 1 FROM Activiteitsvorm WHERE activiteitsvormId = 'AV05')
        INSERT INTO Activiteitsvorm (activiteitsvormId, naam)
        VALUES ('AV05', N'workshop');

    -- 2 Deelnamevorm aanvullend
    IF NOT EXISTS (SELECT 1 FROM DeelnameVorm WHERE deelnamevormId = 'DV02')
        INSERT INTO DeelnameVorm (deelnamevormId, naam)
        VALUES ('DV02', N'early bird');

    -- 3 Activiteit toevoegen als concept
    IF NOT EXISTS (SELECT 1 FROM Activiteit WHERE activiteitId = 'A05')
        INSERT INTO Activiteit (activiteitId, code, titel, beschrijving, capaciteit, publicatieStatus, locatieId, activiteitsvormId, vervolgActiviteitId)
        VALUES ('A05', 'EVT005', N'SQL-workshop', N'Praktische workshop over SQL en databases', 20, 'concept', 'L04', 'AV05', NULL);

    -- 4 Activiteitmoment toevoegen
    IF NOT EXISTS (SELECT 1 FROM ActiviteitMoment WHERE momentId = 'M07')
        INSERT INTO ActiviteitMoment (momentId, startDatumTijd, eindDatumTijd, activiteitId)
        VALUES ('M07', '2027-01-15T10:00:00', '2027-01-15T12:00:00', 'A05');

    -- 5 Activiteit publiceren
    UPDATE Activiteit
    SET publicatieStatus = 'gepubliceerd'
    WHERE activiteitId = 'A05' AND publicatieStatus = 'concept';

    -- 6 Contactgegevens aangevuld
    IF NOT EXISTS (SELECT 1 FROM ContactKanaal WHERE contactkanaalId = 'CK03')
        INSERT INTO ContactKanaal (contactkanaalId, soort, waarde, persoonId)
        VALUES ('CK03', N'e-mail', N'lisa.deboer@example.nl', 'P005');

    -- 7 Oorspronkelijke aanmelding herstelld
    UPDATE Aanmelding
    SET aanmelddatum = '2026-10-01', deelnamevormId = 'DV02'
    WHERE aanmeldingId = 'AM012'
    AND (aanmelddatum <> '2026-10-01' OR deelnamevormId <> 'DV02');

    -- 8 Ontbrekende aanmeldingen toegevoegd
    IF NOT EXISTS (SELECT 1 FROM Aanmelding WHERE aanmeldingId = 'AM014')
        INSERT INTO Aanmelding (aanmeldingId, aanmelddatum, status, reserveringVervaltOp, persoonId, activiteitId, deelnamevormId)
        VALUES ('AM014', '2026-10-03', 'wachtlijst', NULL, 'P006', 'A04', 'DV01');

    IF NOT EXISTS (SELECT 1 FROM Aanmelding WHERE aanmeldingId = 'AM020')
        INSERT INTO Aanmelding (aanmeldingId, aanmelddatum, status, reserveringVervaltOp, persoonId, activiteitId, deelnamevormId)
        VALUES ('AM020', '2026-12-11', 'bevestigd', NULL, 'P001', 'A02', 'DV03');

    IF NOT EXISTS (SELECT 1 FROM Aanmelding WHERE aanmeldingId = 'AM021')
        INSERT INTO Aanmelding (aanmeldingId, aanmelddatum, status, reserveringVervaltOp, persoonId, activiteitId, deelnamevormId)
        VALUES ('AM021', '2026-10-25', 'geannuleerd', NULL, 'P005', 'A02', 'DV03');

    -- 9 Ontbrekende betalingen toegevoegd
    IF NOT EXISTS (SELECT 1 FROM Betaling WHERE betalingId = 'B013')
        INSERT INTO Betaling (betalingId, aanmeldingId, betaalstatus)
        VALUES ('B013', 'AM020', 'betaald');

    IF NOT EXISTS (SELECT 1 FROM Betaling WHERE betalingId = 'B014')
        INSERT INTO Betaling (betalingId, aanmeldingId, betaalstatus)
        VALUES ('B014', 'AM021', 'terugbetaald');

    COMMIT;
    PRINT 'Testdata aangevuld';

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK;
    THROW;
END CATCH;
GO

-- Controle testdata
SELECT *
FROM Aanmelding
ORDER BY aanmeldingId;

SELECT *
FROM Betaling
ORDER BY betalingId;

SELECT A.activiteitId, A.titel, A.capaciteit, COUNT(AM.aanmeldingId) AS bezetting
FROM Activiteit A
LEFT JOIN Aanmelding AM
ON A.activiteitId = AM.activiteitId
AND AM.status IN ('bevestigd', 'betaling_in_afwachting')
GROUP BY A.activiteitId, A.titel, A.capaciteit
ORDER BY A.activiteitId;

SELECT @@TRANCOUNT AS openstaandeTransacties;
GO
