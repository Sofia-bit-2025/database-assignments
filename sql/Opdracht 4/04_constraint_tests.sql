-- Opdracht 4 - Campus EventDesk
USE [CampusEventDesk_Opdracht4];
GO

SET XACT_ABORT ON;
GO

-- 1 NOT NULL constraint
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Locatie
        (locatieId, aanduiding)
    VALUES
        ('LT01', NULL);

    ROLLBACK TRANSACTION;

    SELECT
        'T01' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T01' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 515 THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- 2 FOREIGN KEY constraint persoon
--  foutcode 547.

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Aanmelding
        (aanmeldingId, aanmelddatum, status,
         reserveringVervaltOp, persoonId,
         activiteitId, deelnamevormId)
    VALUES
        ('AMT02', '2026-11-28', 'bevestigd',
         NULL, 'P999', 'A02', 'DV01');

    ROLLBACK TRANSACTION;

    SELECT
        'T02' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T02' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 547
             AND ERROR_MESSAGE() LIKE '%FK_Aanmelding_Persoon%'
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- 3 UNIQUE constraint
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Activiteit
        (activiteitId, code, titel, beschrijving,
         capaciteit, publicatieStatus, locatieId,
         activiteitsvormId, vervolgActiviteitId)
    VALUES
        ('AT03', 'EVT002', N'Testworkshop',
         N'Test van unieke activiteitcode',
         20, 'concept', 'L02', 'AV02', NULL);

    ROLLBACK TRANSACTION;

    SELECT
        'T03' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T03' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 2627
             AND ERROR_MESSAGE() LIKE '%UQ_Activiteit_Code%'
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- 4 CHECK constraint capaciteit
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Activiteit
        (activiteitId, code, titel, beschrijving,
         capaciteit, publicatieStatus, locatieId,
         activiteitsvormId, vervolgActiviteitId)
    VALUES
        ('AT04', 'EVT-T04', N'Testactiviteit',
         N'Test van negatieve capaciteit',
         -5, 'concept', 'L02', 'AV02', NULL);

    ROLLBACK TRANSACTION;

    SELECT
        'T04' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T04' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 547
             AND ERROR_MESSAGE() LIKE '%CK_Activiteit_Capaciteit%'
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

--  Transactiestatus

SELECT
    @@TRANCOUNT AS aantalOpenTransacties,
    XACT_STATE() AS transactieStatus;
GO

--  Integriteit van bestaande gegevens

DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
GO
