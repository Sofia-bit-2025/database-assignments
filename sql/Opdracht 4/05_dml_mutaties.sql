-- DML mutaties Opdracht 4.
-- Opnieuw aanmelden na annulering, betalen en bevestigen.
-- Tijdelijke testrecords worden aan het eind verwijderd.

USE [CampusEventDesk_Opdracht4];
GO

SET XACT_ABORT ON;
GO
DECLARE @aantalRijen INT;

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
    OR EXISTS
    (
        SELECT 1
        FROM dbo.Betaling
        WHERE betalingId = 'B012'
    )
    BEGIN
        ;THROW 51001,
            N'Verkeerde uitgangssituatie. Controleer de testdata en tijdelijke ID''s.',
            1;
    END;

    -- 1 INSERT Aanmelding
    INSERT INTO dbo.Aanmelding
        (aanmeldingId,
        aanmelddatum,
        status,
         reserveringVervaltOp,
         persoonId,
         activiteitId,
         deelnamevormId)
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
            N'INSERT van aanmelding AM019 voegde niet precies één rij toe.',
            1;
    END;

    SELECT N'INSERT Aanmelding AM019' AS mutatie,
           @aantalRijen AS aantalRijen;

    -- 2 INSERT Betaling
    INSERT INTO dbo.Betaling
        (betalingId, aanmeldingId)
    SELECT
        'B012',
        A.aanmeldingId
    FROM dbo.Aanmelding AS A
    WHERE A.aanmeldingId = 'AM019'
      AND A.status = 'betaling_in_afwachting';

    SET @aantalRijen = @@ROWCOUNT;

    IF @aantalRijen <> 1
    BEGIN
        ;THROW 51003,
            N'INSERT van betaling B012 voegde niet precies één rij toe.',
            1;
    END;

    SELECT N'INSERT Betaling B012' AS mutatie,
           @aantalRijen AS aantalRijen;

    -- 3 UPDATE Betaling
    UPDATE B
    SET betaalstatus = 'betaald'
    FROM dbo.Betaling AS B
    INNER JOIN dbo.Aanmelding AS A
        ON A.aanmeldingId = B.aanmeldingId
    WHERE B.betalingId = 'B012'
      AND B.betaalstatus = 'in_behandeling'
      AND A.status = 'betaling_in_afwachting';

    SET @aantalRijen = @@ROWCOUNT;

    IF @aantalRijen <> 1
    BEGIN
        ;THROW 51004,
            N'UPDATE van betaling B012 wijzigde niet precies één rij.',
            1;
    END;

    SELECT N'UPDATE Betaling B012 naar betaald' AS mutatie,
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
            N'UPDATE van aanmelding AM019 wijzigde niet precies één rij.',
            1;
    END;

    SELECT N'UPDATE Aanmelding AM019 naar bevestigd' AS mutatie,
           @aantalRijen AS aantalRijen;

    -- Tussentijdse controle na INSERT en UPDATE

    SELECT
        A.aanmeldingId,
        A.persoonId,
        A.activiteitId,
        A.status AS aanmeldstatus,
        A.reserveringVervaltOp,
        B.betalingId,
        B.betaalstatus
    FROM dbo.Aanmelding AS A
    INNER JOIN dbo.Betaling AS B
        ON B.aanmeldingId = A.aanmeldingId
    WHERE A.aanmeldingId = 'AM019'
      AND B.betalingId = 'B012';

    -- 5 DELETE Betaling
    DELETE B
    FROM dbo.Betaling AS B
    INNER JOIN dbo.Aanmelding AS A
        ON A.aanmeldingId = B.aanmeldingId
    WHERE B.betalingId = 'B012'
      AND A.aanmeldingId = 'AM019';

    SET @aantalRijen = @@ROWCOUNT;

    IF @aantalRijen <> 1
    BEGIN
        ;THROW 51006,
            N'DELETE van betaling B012 verwijderde niet precies één rij.',
            1;
    END;

    SELECT N'DELETE Betaling B012' AS mutatie,
           @aantalRijen AS aantalRijen;

    -- 6 DELETE Aanmelding
    DELETE A
    FROM dbo.Aanmelding AS A
    INNER JOIN dbo.Persoon AS P
        ON P.persoonId = A.persoonId
    WHERE A.aanmeldingId = 'AM019'
      AND P.persoonId = 'P006'
      AND A.status = 'bevestigd';

    SET @aantalRijen = @@ROWCOUNT;

    IF @aantalRijen <> 1
    BEGIN
        ;THROW 51007,
            N'DELETE van aanmelding AM019 verwijderde niet precies één rij.',
            1;
    END;

    SELECT N'DELETE Aanmelding AM019' AS mutatie,
           @aantalRijen AS aantalRijen;

    COMMIT TRANSACTION;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    ;THROW;

END CATCH;
GO
