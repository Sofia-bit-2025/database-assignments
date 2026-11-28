-- Controle testdata

USE [CampusEventDesk_Opdracht4];
GO

-- Controle 1: Aantal records per tabel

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

-- Controle 2: Totaal aantal records

SELECT
    (SELECT COUNT(*) FROM dbo.Locatie) +
    (SELECT COUNT(*) FROM dbo.Activiteitsvorm) +
    (SELECT COUNT(*) FROM dbo.DeelnameVorm) +
    (SELECT COUNT(*) FROM dbo.Persoon) +
    (SELECT COUNT(*) FROM dbo.Activiteit) +
    (SELECT COUNT(*) FROM dbo.ActiviteitMoment) +
    (SELECT COUNT(*) FROM dbo.Aanmelding) +
    (SELECT COUNT(*) FROM dbo.Betaling)
    AS totaalAantalRecords;
GO

-- Controle 3: Referentiële integriteit en CHECK constraints

DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
GO

-- Controle 4: Variatie in deelnemertypes

SELECT
    typeDeelnemer,
    COUNT(*) AS aantalPersonen
FROM dbo.Persoon
GROUP BY typeDeelnemer
ORDER BY typeDeelnemer;
GO

-- Controle 6: Variatie in publicatiestatussen

SELECT
    publicatieStatus,
    COUNT(*) AS aantalActiviteiten
FROM dbo.Activiteit
GROUP BY publicatieStatus
ORDER BY publicatieStatus;
GO

-- Controle 7: Aantal momenten per activiteit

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

-- Controle 8: Variatie in aanmeldstatussen

SELECT
    status,
    COUNT(*) AS aantalAanmeldingen
FROM dbo.Aanmelding
GROUP BY status
ORDER BY status;
GO

-- Controle 9: Variatie in betaalstatussen


-- Controle 10: Variatie in betaalbedragen

SELECT
    COUNT(*) AS aantalBetalingen,
    MIN(bedrag) AS laagsteBedrag,
    MAX(bedrag) AS hoogsteBedrag,
    AVG(bedrag) AS gemiddeldBedrag,
    SUM(bedrag) AS totaalBedrag
FROM dbo.Betaling;
GO

-- Controle 11: Aanmeldhistorie

SELECT
    aanmeldingId,
    persoonId,
    activiteitId,
    aanmelddatum,
    status
FROM dbo.Aanmelding
WHERE persoonId = 'P001'
  AND activiteitId = 'A01'
ORDER BY aanmelddatum;
GO

-- Controle 12: Dubbele actieve aanmeldingen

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

-- Controle 13: Reserveringen met betaling in afwachting

SELECT
    aanmeldingId,
    persoonId,
    activiteitId,
    status,
    reserveringVervaltOp
FROM dbo.Aanmelding
WHERE status = 'betaling_in_afwachting';
GO

-- Controle 14: Ontbrekende verplichte reserveringsvervaltijd

SELECT
    aanmeldingId,
    status,
    reserveringVervaltOp
FROM dbo.Aanmelding
WHERE status = 'betaling_in_afwachting'
  AND reserveringVervaltOp IS NULL;
GO

-- Controle 15: Self-reference tussen activiteiten

SELECT
    a.activiteitId,
    a.titel AS activiteit,
    a.vervolgActiviteitId,
    v.titel AS vervolgActiviteit
FROM dbo.Activiteit AS a
INNER JOIN dbo.Activiteit AS v
    ON a.vervolgActiviteitId = v.activiteitId;
GO

-- Controle 16: Activiteiten die naar zichzelf verwijzen

SELECT
    activiteitId,
    titel,
    vervolgActiviteitId
FROM dbo.Activiteit
WHERE activiteitId = vervolgActiviteitId;
GO