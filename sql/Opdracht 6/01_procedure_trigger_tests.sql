-- Opdracht 6 Campus EventDesk.
-- Stored Procedure, Trigger en tests.
--
-- Voorbereiding:
-- Hergebruik de volgende bestanden uit Opdracht 5:
-- 01_create_tables_eventdesk_opdracht5.sql
-- 02_insert_testdata.sql
-- 03_aanvullende_testdata.sql
-- Gebruik CampusEventDesk_Opdracht6 als databasenaam.
-- Transactielogica overgenomen uit 06_transactie.sql.

USE [CampusEventDesk_Opdracht6];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- 1 Stored Procedure
-- Opnieuw aanmelden na annulering, betalen en bevestigen.

CREATE OR ALTER PROCEDURE dbo.OpnieuwAanmeldenEnBetalen
    @oudeAanmeldingId VARCHAR(10),
    @nieuweAanmeldingId VARCHAR(10),
    @betalingId VARCHAR(10),
    @persoonId VARCHAR(10),
    @activiteitCode VARCHAR(20),
    @deelnamevormId VARCHAR(10),
    @aanmelddatum DATE,
    @reserveringVervaltOp DATETIME2(0)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @aantalRijen INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Controle uitgangssituatie

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.Aanmelding AS A
            INNER JOIN dbo.Activiteit AS V
                ON V.activiteitId = A.activiteitId
            WHERE A.aanmeldingId = @oudeAanmeldingId
              AND A.persoonId = @persoonId
              AND V.code = @activiteitCode
              AND A.status = 'geannuleerd'
        )
        OR EXISTS
        (
            SELECT 1
            FROM dbo.Aanmelding
            WHERE aanmeldingId = @nieuweAanmeldingId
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
            @nieuweAanmeldingId,
            @aanmelddatum,
            'betaling_in_afwachting',
            @reserveringVervaltOp,
            P.persoonId,
            A.activiteitId,
            D.deelnamevormId
        FROM dbo.Persoon AS P
        INNER JOIN dbo.Activiteit AS A
            ON A.code = @activiteitCode
        INNER JOIN dbo.DeelnameVorm AS D
            ON D.deelnamevormId = @deelnamevormId
        WHERE P.persoonId = @persoonId
          AND D.naam = N'betaald';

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
        WHERE A.aanmeldingId = @nieuweAanmeldingId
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
        WHERE A.aanmeldingId = @nieuweAanmeldingId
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
END;
GO

-- 2 Trigger
-- Betaalde deelname alleen bevestigen na succesvolle betaling.

CREATE OR ALTER TRIGGER dbo.TR_Aanmelding_BevestigingBetaling
ON dbo.Aanmelding
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        INNER JOIN dbo.DeelnameVorm AS D
            ON D.deelnamevormId = i.deelnamevormId
        WHERE i.status = 'bevestigd'
          AND D.naam = N'betaald'
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.Betaling AS B
              WHERE B.aanmeldingId = i.aanmeldingId
                AND B.betaalstatus = 'betaald'
          )
    )
    BEGIN
        ;THROW 50003,
            N'Een betaalde deelname mag pas na succesvolle betaling worden bevestigd.',
            1;
    END;
END;
GO

-- 3 Test Stored Procedure ROLLBACK
-- B008 bestaat al. De INSERT van Betaling moet mislukken.
-- De eerder toegevoegde aanmelding AM019 moet verdwijnen.

SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET IMPLICIT_TRANSACTIONS OFF;
GO

SELECT N'Test 1 - Voor ROLLBACK' AS test;

SELECT *
FROM dbo.Aanmelding
ORDER BY aanmeldingId;

SELECT *
FROM dbo.Betaling
ORDER BY betalingId;

DECLARE @foutOpgetreden BIT = 0;

BEGIN TRY

    EXEC dbo.OpnieuwAanmeldenEnBetalen
        @oudeAanmeldingId = 'AM016',
        @nieuweAanmeldingId = 'AM019',
        @betalingId = 'B008',
        @persoonId = 'P006',
        @activiteitCode = 'EVT002',
        @deelnamevormId = 'DV03',
        @aanmelddatum = '2026-10-23',
        @reserveringVervaltOp = '2026-10-24T17:00:00';

END TRY
BEGIN CATCH

    IF ERROR_NUMBER() <> 2627
       OR ERROR_MESSAGE() NOT LIKE '%PK_Betaling%'
    BEGIN
        ;THROW;
    END;

    SET @foutOpgetreden = 1;

    SELECT ERROR_NUMBER() AS foutnummer,
           ERROR_MESSAGE() AS foutmelding;

END CATCH;

SELECT N'Test 1 - Na ROLLBACK' AS test;

SELECT *
FROM dbo.Aanmelding
ORDER BY aanmeldingId;

SELECT *
FROM dbo.Betaling
ORDER BY betalingId;

IF @foutOpgetreden = 0
   OR EXISTS
   (
       SELECT 1
       FROM dbo.Aanmelding
       WHERE aanmeldingId = 'AM019'
   )
   OR (SELECT COUNT(*) FROM dbo.Aanmelding) <> 4
   OR (SELECT COUNT(*) FROM dbo.Betaling) <> 2
   OR @@TRANCOUNT <> 0
BEGIN
    ;THROW 52001, N'Test ROLLBACK mislukt.', 1;
END;

SELECT N'PASS' AS testResultaat,
       N'Procedure ROLLBACK' AS test;

GO

-- 4 Test Stored Procedure COMMIT
-- Geldige invoer. Aanmelding en betaling moeten worden opgeslagen.

SELECT N'Test 2 - Voor COMMIT' AS test;

SELECT *
FROM dbo.Aanmelding
ORDER BY aanmeldingId;

SELECT *
FROM dbo.Betaling
ORDER BY betalingId;

EXEC dbo.OpnieuwAanmeldenEnBetalen
    @oudeAanmeldingId = 'AM016',
    @nieuweAanmeldingId = 'AM019',
    @betalingId = 'B012',
    @persoonId = 'P006',
    @activiteitCode = 'EVT002',
    @deelnamevormId = 'DV03',
    @aanmelddatum = '2026-10-23',
    @reserveringVervaltOp = '2026-10-24T17:00:00';

SELECT N'Test 2 - Na COMMIT' AS test;

SELECT *
FROM dbo.Aanmelding
ORDER BY aanmeldingId;

SELECT *
FROM dbo.Betaling
ORDER BY betalingId;

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.Aanmelding AS A
    INNER JOIN dbo.Betaling AS B
        ON B.aanmeldingId = A.aanmeldingId
    WHERE A.aanmeldingId = 'AM019'
      AND A.status = 'bevestigd'
      AND A.reserveringVervaltOp IS NULL
      AND A.persoonId = 'P006'
      AND A.activiteitId = 'A02'
      AND A.deelnamevormId = 'DV03'
      AND B.betalingId = 'B012'
      AND B.betaalstatus = 'betaald'
)
OR (SELECT COUNT(*) FROM dbo.Aanmelding) <> 5
OR (SELECT COUNT(*) FROM dbo.Betaling) <> 3
OR @@TRANCOUNT <> 0
BEGIN
    ;THROW 52002, N'Test COMMIT mislukt.', 1;
END;

SELECT N'PASS' AS testResultaat,
       N'Procedure COMMIT' AS test;

GO

-- 5 Test Trigger toegestaan
-- AM012 heeft een succesvolle betaling.
-- De wijziging van de aanmelddatum is toegestaan.

SELECT N'Test 3 - Voor UPDATE' AS test;

SELECT A.*, B.betaalstatus
FROM dbo.Aanmelding AS A
INNER JOIN dbo.Betaling AS B
    ON B.aanmeldingId = A.aanmeldingId
WHERE A.aanmeldingId = 'AM012';

UPDATE dbo.Aanmelding
SET aanmelddatum = '2026-10-02'
WHERE aanmeldingId = 'AM012';

SELECT N'Test 3 - Na UPDATE' AS test;

SELECT A.*, B.betaalstatus
FROM dbo.Aanmelding AS A
INNER JOIN dbo.Betaling AS B
    ON B.aanmeldingId = A.aanmeldingId
WHERE A.aanmeldingId = 'AM012';

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.Aanmelding
    WHERE aanmeldingId = 'AM012'
      AND aanmelddatum = '2026-10-02'
      AND status = 'bevestigd'
)
BEGIN
    ;THROW 52003, N'Test Trigger toegestaan mislukt.', 1;
END;

SELECT N'PASS' AS testResultaat,
       N'Trigger toegestaan' AS test;

GO

-- 6 Test Trigger geweigerd multi-row
-- AM011 heeft geen betaling en AM012 is betaald.
-- Een UPDATE raakt beide rijen.
-- Beide wijzigingen moeten worden teruggedraaid.

SELECT N'Test 4 - Voor multi-row UPDATE' AS test;

SELECT A.*, B.betaalstatus
FROM dbo.Aanmelding AS A
LEFT JOIN dbo.Betaling AS B
    ON B.aanmeldingId = A.aanmeldingId
WHERE A.aanmeldingId IN ('AM011', 'AM012')
ORDER BY A.aanmeldingId;

DECLARE @triggerFout BIT = 0;

BEGIN TRY

    UPDATE dbo.Aanmelding
    SET deelnamevormId = 'DV03',
        aanmelddatum = DATEADD(DAY, 1, aanmelddatum)
    WHERE aanmeldingId IN ('AM011', 'AM012');

END TRY
BEGIN CATCH

    IF ERROR_NUMBER() <> 50003
    BEGIN
        ;THROW;
    END;

    SET @triggerFout = 1;

    SELECT ERROR_NUMBER() AS foutnummer,
           ERROR_MESSAGE() AS foutmelding;

END CATCH;

SELECT N'Test 4 - Na multi-row UPDATE' AS test;

SELECT A.*, B.betaalstatus
FROM dbo.Aanmelding AS A
LEFT JOIN dbo.Betaling AS B
    ON B.aanmeldingId = A.aanmeldingId
WHERE A.aanmeldingId IN ('AM011', 'AM012')
ORDER BY A.aanmeldingId;

IF @triggerFout = 0
   OR NOT EXISTS
   (
       SELECT 1
       FROM dbo.Aanmelding
       WHERE aanmeldingId = 'AM011'
         AND deelnamevormId = 'DV01'
         AND aanmelddatum = '2026-09-30'
         AND status = 'bevestigd'
   )
   OR NOT EXISTS
   (
       SELECT 1
       FROM dbo.Aanmelding
       WHERE aanmeldingId = 'AM012'
         AND deelnamevormId = 'DV03'
         AND aanmelddatum = '2026-10-02'
         AND status = 'bevestigd'
   )
   OR @@TRANCOUNT <> 0
BEGIN
    ;THROW 52004, N'Test Trigger multi-row mislukt.', 1;
END;

SELECT N'PASS' AS testResultaat,
       N'Trigger multi-row geweigerd' AS test;

GO

-- 7 Eindcontrole

SELECT DB_NAME() AS databaseNaam;

SELECT name AS procedureNaam
FROM sys.procedures;

SELECT name AS triggerNaam,
       OBJECT_NAME(parent_id) AS tabel,
       is_disabled
FROM sys.triggers
WHERE parent_class = 1;

SELECT *
FROM dbo.Aanmelding
ORDER BY aanmeldingId;

SELECT *
FROM dbo.Betaling
ORDER BY betalingId;

SELECT COUNT(*) AS aantalAanmeldingen
FROM dbo.Aanmelding;

SELECT COUNT(*) AS aantalBetalingen
FROM dbo.Betaling;

SELECT SUM(rows) AS totaalAantalRecords
FROM sys.partitions
WHERE object_id IN
(
    SELECT object_id
    FROM sys.tables
)
AND index_id IN (0, 1);

DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;

SELECT @@TRANCOUNT AS openstaandeTransacties;

GO
