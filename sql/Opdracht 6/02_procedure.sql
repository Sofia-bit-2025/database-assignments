USE [CampusEventDesk_Opdracht6];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Opnieuw aanmelden na annulering, betalen en bevestigen
CREATE OR ALTER PROCEDURE dbo.OpnieuwAanmeldenEnBetalen
    @oudeAanmeldingId VARCHAR(10),
    @nieuweAanmeldingId VARCHAR(10),
    @betalingId VARCHAR(10),
    @persoonId VARCHAR(10),
    @activiteitId VARCHAR(10),
    @deelnamevormId VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;
    SET IMPLICIT_TRANSACTIONS OFF;
    SET XACT_ABORT OFF;

    BEGIN TRANSACTION;

    -- Controle uitgangssituatie
    IF NOT EXISTS (SELECT 1
        FROM Aanmelding
        WHERE aanmeldingId = @oudeAanmeldingId AND status = 'geannuleerd'
        AND persoonId = @persoonId AND activiteitId = @activiteitId)
    OR EXISTS (SELECT 1
        FROM Aanmelding
        WHERE aanmeldingId = @nieuweAanmeldingId)
    OR NOT EXISTS (SELECT 1
        FROM DeelnameVorm
        WHERE deelnamevormId = @deelnamevormId AND naam = N'betaald')
    BEGIN
        ROLLBACK;
        PRINT 'Onjuiste uitgangssituatie';
        RETURN;
    END;

    -- 1 nieuwe aanmelding registreren
    INSERT INTO Aanmelding (aanmeldingId, aanmelddatum, status, reserveringVervaltOp, persoonId, activiteitId, deelnamevormId)
    VALUES (@nieuweAanmeldingId, CAST(GETDATE() AS DATE), 'betaling_in_afwachting', DATEADD(DAY, 1, GETDATE()), @persoonId, @activiteitId, @deelnamevormId);

    IF @@ERROR <> 0 OR @@ROWCOUNT <> 1
    BEGIN
        IF @@TRANCOUNT > 0
            ROLLBACK;
        PRINT 'Aanmelding niet geregistreerd';
        RETURN;
    END;

    -- tussencontrole
    SELECT *
    FROM Aanmelding
    WHERE aanmeldingId = @nieuweAanmeldingId;

    -- 2 betaling registreren
    INSERT INTO Betaling (betalingId, aanmeldingId, betaalstatus)
    VALUES (@betalingId, @nieuweAanmeldingId, 'in_behandeling');

    IF @@ERROR <> 0 OR @@ROWCOUNT <> 1
    BEGIN
        IF @@TRANCOUNT > 0
            ROLLBACK;
        PRINT 'Betaling niet geregistreerd. Transactie teruggedraaid.';
        RETURN;
    END;

    -- 3 betaling verwerken
    UPDATE Betaling
    SET betaalstatus = 'betaald'
    WHERE betalingId = @betalingId AND aanmeldingId = @nieuweAanmeldingId
    AND betaalstatus = 'in_behandeling';

    IF @@ERROR <> 0 OR @@ROWCOUNT <> 1
    BEGIN
        IF @@TRANCOUNT > 0
            ROLLBACK;
        PRINT 'Betaling niet verwerkt';
        RETURN;
    END;

    -- 4 aanmelding bevestigen
    UPDATE Aanmelding
    SET status = 'bevestigd', reserveringVervaltOp = NULL
    WHERE aanmeldingId = @nieuweAanmeldingId AND status = 'betaling_in_afwachting'
    AND reserveringVervaltOp > GETDATE()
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
END;
GO

-- controle procedure en parameters
SELECT name AS procedureNaam
FROM sys.procedures;

SELECT name AS parameterNaam, TYPE_NAME(user_type_id) AS datatype, max_length
FROM sys.parameters
WHERE object_id = OBJECT_ID('dbo.OpnieuwAanmeldenEnBetalen')
ORDER BY parameter_id;
GO
