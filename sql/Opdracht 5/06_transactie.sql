-- Opnieuw aanmelden na annulering, betalen en bevestigen

USE [CampusEventDesk_Opdracht5];
GO

SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

DECLARE @betalingId VARCHAR(10) = 'B012';

BEGIN TRY
    BEGIN TRANSACTION;

    -- Controle uitgangssituatie
    IF NOT EXISTS (
        SELECT 1
        FROM Aanmelding
        WHERE aanmeldingId = 'AM016'
        AND status = 'geannuleerd'
        AND persoonId = 'P006'
        AND activiteitId = 'A02'
    )
    OR EXISTS (
        SELECT 1
        FROM Aanmelding
        WHERE aanmeldingId = 'AM019'
    )
    BEGIN
        ;THROW 51001, N'Onjuiste uitgangssituatie', 1;
    END;

    -- 1 Nieuwe aanmelding registreren
    INSERT INTO Aanmelding (aanmeldingId, aanmelddatum, status, reserveringVervaltOp, persoonId, activiteitId, deelnamevormId)
    VALUES ('AM019', CAST('20261023' AS DATE), 'betaling_in_afwachting', CAST('2026-10-24T17:00:00' AS DATETIME2(0)), 'P006', 'A02', 'DV03');

    -- 2 Betaling registreren
    INSERT INTO Betaling (betalingId, aanmeldingId, betaalstatus)
    VALUES (@betalingId, 'AM019', 'in_behandeling');

    -- 3 Betaling verwerken
    UPDATE Betaling
    SET betaalstatus = 'betaald'
    WHERE betalingId = @betalingId
    AND aanmeldingId = 'AM019'
    AND betaalstatus = 'in_behandeling';

    IF @@ROWCOUNT <> 1
    BEGIN
        ;THROW 51002, N'Betaling niet verwerkt', 1;
    END;

    -- 4 Aanmelding bevestigen
    UPDATE Aanmelding
    SET status = 'bevestigd', reserveringVervaltOp = NULL
    WHERE aanmeldingId = 'AM019'
    AND status = 'betaling_in_afwachting'
    AND aanmeldingId IN (
        SELECT aanmeldingId
        FROM Betaling
        WHERE betaalstatus = 'betaald'
    );

    IF @@ROWCOUNT <> 1
    BEGIN
        ;THROW 51003, N'Aanmelding niet bevestigd', 1;
    END;

    COMMIT;

    SELECT 'COMMIT' AS transactieresultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
    BEGIN
        ROLLBACK;

        SELECT 'ROLLBACK' AS transactieresultaat,
               ERROR_NUMBER() AS foutnummer,
               ERROR_MESSAGE() AS foutmelding;
    END;

    THROW;

END CATCH;
GO
