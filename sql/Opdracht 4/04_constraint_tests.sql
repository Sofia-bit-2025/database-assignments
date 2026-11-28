-- Opdracht 4 - Campus EventDesk
USE [CampusEventDesk_Opdracht4];
GO

SET XACT_ABORT ON;
GO

-- 1: NOT NULL-constraint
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

-- T2: PRIMARY KEY-constraint
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Locatie
        (locatieId, aanduiding)
    VALUES
        ('L01', N'Testlocatie');

    ROLLBACK TRANSACTION;

    SELECT
        'T02' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T2' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 2627 THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- T4: UNIQUE-constraint
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Activiteit
        (activiteitId, code, titel, beschrijving,
         capaciteit, publicatieStatus, locatieId,
         activiteitsvormId, vervolgActiviteitId)
    VALUES
        ('AT04', 'EVT001', N'Testworkshop',
         N'Test van unieke activiteitcode',
         20, 'concept', 'L01', 'AV01', NULL);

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
            WHEN ERROR_NUMBER() = 2627
             AND ERROR_MESSAGE() LIKE '%UQ_Activiteit_Code%'
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- T5: CHECK constraint capaciteit
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Activiteit
        (activiteitId, code, titel, beschrijving,
         capaciteit, publicatieStatus, locatieId,
         activiteitsvormId, vervolgActiviteitId)
    VALUES
        ('AT05', 'EVT-T05', N'Testactiviteit',
         N'Test van negatieve capaciteit',
         -5, 'concept', 'L01', 'AV01', NULL);

    ROLLBACK TRANSACTION;

    SELECT
        'T05' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T05' AS testId,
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

-- T6: CHECK-constraint tijdsbereik
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.ActiviteitMoment
        (momentId, startDatumTijd, eindDatumTijd, activiteitId)
    VALUES
        ('MT06', '2026-12-15T14:00:00',
         '2026-12-15T10:00:00', 'A01');

    ROLLBACK TRANSACTION;

    SELECT
        'T06' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T06' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 547
             AND ERROR_MESSAGE() LIKE '%CK_ActiviteitMoment_Tijd%'
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- T7: CHECK-constraint subtypegegevens
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Persoon
        (persoonId, naam, typeDeelnemer, studentnummer,
         medewerkernummer, externeOrganisatieNaam)
    VALUES
        ('PT07', N'Testpersoon', 'StudentDeelnemer',
         NULL, NULL, NULL);

    ROLLBACK TRANSACTION;

    SELECT
        'T07' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T07' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 547
             AND ERROR_MESSAGE() LIKE '%CK_Persoon_Subtype%'
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- T8: CHECK-constraint reserveringsvervaltijd
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Aanmelding
        (aanmeldingId, aanmelddatum, status,
         reserveringVervaltOp, persoonId,
         activiteitId, deelnamevormId)
    VALUES
        ('AMT08', '2026-11-28',
         'betaling_in_afwachting',
         NULL, 'P002', 'A06', 'DV03');

    ROLLBACK TRANSACTION;

    SELECT
        'T08' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T08' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 547
             AND ERROR_MESSAGE() LIKE '%CK_Aanmelding_Reservering%'
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- T9: CHECK-constraint eigen vervolgactiviteit
BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE dbo.Activiteit
    SET vervolgActiviteitId = 'A01'
    WHERE activiteitId = 'A01';

    ROLLBACK TRANSACTION;

    SELECT
        'T09' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T09' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 547
             AND ERROR_MESSAGE() LIKE '%CK_Activiteit_GeenEigenVervolg%'
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- T10: Gefilterde unieke index
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Aanmelding
        (aanmeldingId, aanmelddatum, status,
         reserveringVervaltOp, persoonId,
         activiteitId, deelnamevormId)
    VALUES
        ('AMT10', '2026-11-28', 'bevestigd',
         NULL, 'P001', 'A01', 'DV01');

    ROLLBACK TRANSACTION;

    SELECT
        'T10' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T10' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 2601
             AND ERROR_MESSAGE() LIKE '%UX_Aanmelding_EenActievePoging%'
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- T11: UNIQUE constraint betaling
-- Verwachte foutcode: 2627

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Betaling
        (betalingId, aanmeldingId, bedrag, betaalstatus)
    VALUES
        ('BT11', 'AM002', 15.00, 'betaald');

    ROLLBACK TRANSACTION;

    SELECT
        'T11' AS testId,
        'MISLUKT - Ongeldige invoer geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T11' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 2627
             AND ERROR_MESSAGE() LIKE '%UQ_Betaling_Aanmelding%'
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- T12: Trigger publicatie zonder activiteitmoment
BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE dbo.Activiteit
    SET publicatieStatus = 'gepubliceerd'
    WHERE activiteitId = 'A05';

    ROLLBACK TRANSACTION;

    SELECT
        'T12' AS testId,
        'MISLUKT - Ongeldige publicatie geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T12' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 50001
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- T13: Trigger behoud activiteitmoment
BEGIN TRY
    BEGIN TRANSACTION;

    DELETE FROM dbo.ActiviteitMoment
    WHERE momentId = 'M01';

    ROLLBACK TRANSACTION;

    SELECT
        'T13' AS testId,
        'MISLUKT - Ongeldige verwijdering geaccepteerd' AS resultaat;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        'T13' AS testId,
        CASE
            WHEN ERROR_NUMBER() = 50002
            THEN 'GESLAAGD'
            ELSE 'MISLUKT - Onverwachte fout'
        END AS resultaat,
        ERROR_NUMBER() AS foutcode,
        ERROR_MESSAGE() AS foutmelding;

END CATCH;
GO

-- Eindcontrole 1:oorspronkelijke testdataset behouden

SELECT 'Locatie' AS tabelNaam, COUNT(*) AS aantal
FROM dbo.Locatie

UNION ALL

SELECT 'Activiteitsvorm', COUNT(*)
FROM dbo.Activiteitsvorm

UNION ALL

SELECT 'DeelnameVorm', COUNT(*)
FROM dbo.DeelnameVorm

UNION ALL

SELECT 'Persoon', COUNT(*)
FROM dbo.Persoon

UNION ALL

SELECT 'Activiteit', COUNT(*)
FROM dbo.Activiteit

UNION ALL

SELECT 'ActiviteitMoment', COUNT(*)
FROM dbo.ActiviteitMoment

UNION ALL

SELECT 'Aanmelding', COUNT(*)
FROM dbo.Aanmelding

UNION ALL

SELECT 'Betaling', COUNT(*)
FROM dbo.Betaling;
GO

-- Eindcontrole 2: Behoud oorspronkelijke vervolgactiviteit

SELECT activiteitId, vervolgActiviteitId
FROM dbo.Activiteit
WHERE activiteitId = 'A01';
GO

-- Eindcontrole 3: Behoud oorspronkelijke publicatiestatus

SELECT activiteitId, publicatieStatus
FROM dbo.Activiteit
WHERE activiteitId = 'A05';
GO

-- Eindcontrole 4: Behoud oorspronkelijk activiteitmoment

SELECT momentId, activiteitId
FROM dbo.ActiviteitMoment
WHERE momentId = 'M01';
GO

-- Eindcontrole 5: Transactiestatus

SELECT
    @@TRANCOUNT AS aantalOpenTransacties,
    XACT_STATE() AS transactieStatus;
GO

-- Eindcontrole 6: Integriteit van bestaande gegevens

DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
GO