-- Opdracht 4 - Campus EventDesk
USE [CampusEventDesk_Opdracht4];
GO

SET XACT_ABORT ON;
GO

-- Mutatielog voor het registreren van uitgevoerde bewerkingen

DECLARE @MutatieLog TABLE
(
    mutatievolgorde INT IDENTITY(1,1),
    mutatie NVARCHAR(100),
    aantalRijen INT
);

DECLARE @aantalRijen INT;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Controle van de uitgangssituatie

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

    -- D01: INSERT Aanmelding
        INSERT INTO dbo.Aanmelding
        (aanmeldingId, aanmelddatum, status,
         reserveringVervaltOp, persoonId,
         activiteitId, deelnamevormId)
    SELECT
        'AM019',
        CONVERT(DATE, '2026-10-23', 23),
        'betaling_in_afwachting',
        CONVERT(DATETIME2(0), '2026-10-24T17:00:00', 126),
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

    INSERT INTO @MutatieLog (mutatie, aantalRijen)
    VALUES (N'INSERT Aanmelding AM019', @aantalRijen);

    -- D02: INSERT Betaling
        INSERT INTO dbo.Betaling
        (betalingId, aanmeldingId, bedrag, betaalstatus)
    SELECT
        'B012',
        A.aanmeldingId,
        25.00,
        'in_behandeling'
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

    INSERT INTO @MutatieLog (mutatie, aantalRijen)
    VALUES (N'INSERT Betaling B012', @aantalRijen);

    -- D03: UPDATE Betaling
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

    INSERT INTO @MutatieLog (mutatie, aantalRijen)
    VALUES (N'UPDATE Betaling B012 naar betaald', @aantalRijen);

    -- D04: UPDATE Aanmelding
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

    INSERT INTO @MutatieLog (mutatie, aantalRijen)
    VALUES (N'UPDATE Aanmelding AM019 naar bevestigd', @aantalRijen);

        -- Tussentijdse controle na INSERT en UPDATE

    SELECT
        A.aanmeldingId,
        A.persoonId,
        A.activiteitId,
        A.status AS aanmeldstatus,
        A.reserveringVervaltOp,
        B.betalingId,
        B.bedrag,
        B.betaalstatus
    FROM dbo.Aanmelding AS A
    INNER JOIN dbo.Betaling AS B
        ON B.aanmeldingId = A.aanmeldingId
    WHERE A.aanmeldingId = 'AM019'
      AND B.betalingId = 'B012';

    -- D05: DELETE Betaling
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

    INSERT INTO @MutatieLog (mutatie, aantalRijen)
    VALUES (N'DELETE Betaling B012', @aantalRijen);

    -- D06: DELETE Aanmelding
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

    INSERT INTO @MutatieLog (mutatie, aantalRijen)
    VALUES (N'DELETE Aanmelding AM019', @aantalRijen);

    COMMIT TRANSACTION;

    SELECT mutatie, aantalRijen
    FROM @MutatieLog
    ORDER BY mutatievolgorde;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    ;THROW;

END CATCH;
GO