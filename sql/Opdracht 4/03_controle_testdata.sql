-- Controle testdata

USE [CampusEventDesk_Opdracht4];
GO

-- Controle 1 Aantal records per tabel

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
FROM dbo.Betaling

UNION ALL

SELECT 'ContactKanaal', COUNT(*)
FROM dbo.ContactKanaal;
GO

-- Controle 2 Totaal aantal records


SELECT
    (SELECT COUNT(*) FROM dbo.Locatie) +
    (SELECT COUNT(*) FROM dbo.Activiteitsvorm) +
    (SELECT COUNT(*) FROM dbo.DeelnameVorm) +
    (SELECT COUNT(*) FROM dbo.Persoon) +
    (SELECT COUNT(*) FROM dbo.Activiteit) +
    (SELECT COUNT(*) FROM dbo.ActiviteitMoment) +
    (SELECT COUNT(*) FROM dbo.Aanmelding) +
    (SELECT COUNT(*) FROM dbo.Betaling) +
    (SELECT COUNT(*) FROM dbo.ContactKanaal)
    AS totaalAantalRecords;
GO

-- Controle 3 Referentiële integriteit en CHECK constraints


DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
GO

-- Controle 4 Aantal momenten per activiteit


SELECT
    a.activiteitId,
    a.titel,
    a.publicatieStatus,
    COUNT(am.momentId) AS aantalMomenten
FROM dbo.Activiteit AS a
LEFT JOIN dbo.ActiviteitMoment AS am
    ON a.activiteitId = am.activiteitId
GROUP BY
    a.activiteitId,
    a.titel,
    a.publicatieStatus
ORDER BY a.activiteitId;
GO

-- Controle 5 Dubbele actieve aanmeldingen


SELECT
    persoonId,
    activiteitId,
    COUNT(*) AS aantalActieveAanmeldingen
FROM dbo.Aanmelding
WHERE status IN
(
    'wachtlijst',
    'betaling_in_afwachting',
    'bevestigd'
)
GROUP BY
    persoonId,
    activiteitId
HAVING COUNT(*) > 1;
GO
