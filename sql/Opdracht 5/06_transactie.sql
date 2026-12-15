-- Opnieuw aanmelden na annulering, betalen en bevestigen
-- ROLLBACK-test: @betalingId = 'B008', COMMIT-test: @betalingId = 'B012'

USE [CampusEventDesk_Opdracht5];
GO

SET QUOTED_IDENTIFIER ON;
SET IMPLICIT_TRANSACTIONS OFF;
SET XACT_ABORT OFF;

DECLARE @betalingId VARCHAR(10) = 'B012';

BEGIN TRANSACTION;

-- Controle uitgangssituatie
IF NOT EXISTS (SELECT 1
FROM Aanmelding
WHERE aanmeldingId = 'AM016' AND status = 'geannuleerd' AND persoonId = 'P006' AND activiteitId = 'A02')
OR EXISTS (SELECT 1
FROM Aanmelding
WHERE aanmeldingId = 'AM019')
BEGIN
    ROLLBACK;
    PRINT 'Onjuiste uitgangssituatie';
    RETURN;
END;

-- 1 Nieuwe aanmelding registreren
INSERT INTO Aanmelding (aanmeldingId, aanmelddatum, status, reserveringVervaltOp, persoonId, activiteitId, deelnamevormId)
VALUES ('AM019', CAST(GETDATE() AS DATE), 'betaling_in_afwachting', DATEADD(DAY, 1, GETDATE()), 'P006', 'A02', 'DV03');

IF @@ERROR <> 0 OR @@ROWCOUNT <> 1
BEGIN
    IF @@TRANCOUNT > 0
        ROLLBACK;
    PRINT 'Aanmelding niet geregistreerd';
    RETURN;
END;

-- Tussencontrole
SELECT *
FROM Aanmelding
WHERE aanmeldingId = 'AM019';

-- 2 Betaling registreren
INSERT INTO Betaling (betalingId, aanmeldingId, betaalstatus)
VALUES (@betalingId, 'AM019', 'in_behandeling');

IF @@ERROR <> 0 OR @@ROWCOUNT <> 1
BEGIN
    IF @@TRANCOUNT > 0
        ROLLBACK;
    PRINT 'Betaling niet geregistreerd. Transactie teruggedraaid.';
    RETURN;
END;

--3 Betaling verwerken
UPDATE Betaling
SET betaalstatus = 'betaald'
WHERE betalingId = @betalingId AND aanmeldingId = 'AM019' AND betaalstatus = 'in_behandeling';

IF @@ERROR <> 0 OR @@ROWCOUNT <> 1
BEGIN
    IF @@TRANCOUNT > 0
        ROLLBACK;
    PRINT 'Betaling niet verwerkt';
    RETURN;
END;

-- 4 Aanmelding bevestigen
UPDATE Aanmelding
SET status = 'bevestigd', reserveringVervaltOp = NULL
WHERE aanmeldingId = 'AM019' AND status = 'betaling_in_afwachting' AND reserveringVervaltOp > GETDATE()
AND aanmeldingId IN (SELECT aanmeldingId
FROM Betaling
WHERE betaalstatus = 'betaald');

IF @@ERROR <> 0 OR @@ROWCOUNT <> 1
BEGIN
    IF @@TRANCOUNT > 0
        ROLLBACK;
    PRINT 'Aanmelding niet bevestigd';
    RETURN;
END;

COMMIT;
PRINT 'Transactie geslaagd';
GO
