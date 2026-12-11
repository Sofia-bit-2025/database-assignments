-- Transactie Opdracht 5.
-- Opnieuw aanmelden na annulering betalen en bevestigen.

USE [CampusEventDesk_Opdracht5];
GO

SET XACT_ABORT ON;
GO

DECLARE @aantalRijen INT;
DECLARE @betalingId VARCHAR(10) = 'B012';

BEGIN TRY
    BEGIN TRANSACTION;

    -- Controle uitgangssituatie

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Aanmelding
        WHERE aanmeldingId = 'AM016'
          AND persoonId = 'P006'
          AND activiteitId = 'A02'
          AND status = 'geannuleerd'
    )
    OR EXISTS
    (
        SELECT 1
        FROM dbo.Aanmelding
        WHERE aanmeldingId = 'AM019'
    )
    BEGIN
        ;THROW 51001,
            N'Verkeerde uitgangssituatie.',
            1;
    END;

    -- 1 INSERT Aanmelding

    INSERT INTO dbo.Aanmelding
        (aanmeldingId, aanmelddatum, status,
         reserveringVervaltOp, persoonId,
         activiteitId, deelnamevormId)
    SELECT
        'AM019',
        '2026-10-23',
        'betaling_in_afwachting',
        '2026-10-24T17:00:00',
        P.persoonId,
        A.activiteitId,
        D.deelnamevormId
    FROM dbo.Persoon AS P
    INNER JOIN dbo.Activiteit AS A
        ON A.code = 'EVT002'
    INNER JOIN dbo.DeelnameVorm AS D
        ON D.deelnamevormId = 'DV03'
    WHERE P.persoonId = 'P006';

    SET @aantalRijen = @@ROWCOUNT;

    IF @aantalRijen <> 1
    BEGIN
        ;THROW 51002,
            N'INSERT Aanmelding voegde niet precies één rij toe.',
            1;
    END;

    SELECT N'INSERT Aanmelding' AS mutatie,
           @aantalRijen AS aantalRijen;

    -- 2 INSERT Betaling

    INSERT INTO dbo.Betaling
        (betalingId, aanmeldingId)
    SELECT
        @betalingId,
        A.aanmeldingId
    FROM dbo.Aanmelding AS A
    WHERE A.aanmeldingId = 'AM019'
      AND A.status = 'betaling_in_afwachting';

    SET @aantalRijen = @@ROWCOUNT;

    IF @aantalRijen <> 1
    BEGIN
        ;THROW 51003,
            N'INSERT Betaling voegde niet precies één rij toe.',
            1;
    END;

    SELECT N'INSERT Betaling' AS mutatie,
           @aantalRijen AS aantalRijen;

    -- 3 UPDATE Betaling

    UPDATE B
    SET betaalstatus = 'betaald'
    FROM dbo.Betaling AS B
    INNER JOIN dbo.Aanmelding AS A
        ON A.aanmeldingId = B.aanmeldingId
    WHERE B.betalingId = @betalingId
      AND B.betaalstatus = 'in_behandeling'
      AND A.status = 'betaling_in_afwachting';

    SET @aantalRijen = @@ROWCOUNT;

    IF @aantalRijen <> 1
    BEGIN
        ;THROW 51004,
            N'UPDATE Betaling wijzigde niet precies één rij.',
            1;
    END;

    SELECT N'UPDATE Betaling' AS mutatie,
           @aantalRijen AS aantalRijen;

    -- 4 UPDATE Aanmelding

    UPDATE A
    SET
        status = 'bevestigd',
        reserveringVervaltOp = NULL
    FROM dbo.Aanmelding AS A
    INNER JOIN dbo.Betaling AS B
        ON B.aanmeldingId = A.aanmeldingId
    WHERE A.aanmeldingId = 'AM019'
      AND A.status = 'betaling_in_afwachting'
      AND B.betaalstatus = 'betaald';

    SET @aantalRijen = @@ROWCOUNT;

    IF @aantalRijen <> 1
    BEGIN
        ;THROW 51005,
            N'UPDATE Aanmelding wijzigde niet precies één rij.',
            1;
    END;

    SELECT N'UPDATE Aanmelding' AS mutatie,
           @aantalRijen AS aantalRijen;

    COMMIT TRANSACTION;

    SELECT N'COMMIT' AS transactieresultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
    BEGIN
        ROLLBACK TRANSACTION;

        SELECT N'ROLLBACK' AS transactieresultaat;
    END;

    ;THROW;

END CATCH;
GO


SELECT *
FROM dbo.Aanmelding
WHERE aanmeldingId IN ('AM016', 'AM019');
