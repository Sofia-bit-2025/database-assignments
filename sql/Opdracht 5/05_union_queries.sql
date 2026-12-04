-- UNION-queries Opdracht 5

USE [CampusEventDesk_Opdracht5];
GO

-- 7 Combineer de drie deelnemertypen.

SELECT P.persoonId,
       P.naam,
       N'Student' AS deelnemertype,
       P.studentnummer AS kenmerk
FROM dbo.Persoon P
WHERE P.typeDeelnemer = 'StudentDeelnemer'

UNION ALL

SELECT P.persoonId,
       P.naam,
       N'Medewerker',
       P.medewerkernummer
FROM dbo.Persoon P
WHERE P.typeDeelnemer = 'MedewerkerDeelnemer'

UNION ALL

SELECT P.persoonId,
       P.naam,
       N'Extern',
       P.externeOrganisatieNaam
FROM dbo.Persoon P
WHERE P.typeDeelnemer = 'ExterneDeelnemer'

ORDER BY persoonId;

-- 8 Combineer gastlezingen en hybride bijeenkomsten.

SELECT A.activiteitId,
       A.titel,
       AV.naam AS activiteitsvorm
FROM dbo.Activiteit A
INNER JOIN dbo.Activiteitsvorm AV
    ON A.activiteitsvormId = AV.activiteitsvormId
WHERE AV.naam = N'gastlezing'

UNION ALL

SELECT A.activiteitId,
       A.titel,
       AV.naam
FROM dbo.Activiteit A
INNER JOIN dbo.Activiteitsvorm AV
    ON A.activiteitsvormId = AV.activiteitsvormId
WHERE AV.naam = N'hybride bijeenkomst'

ORDER BY activiteitId;

-- 9 Geef unieke personen voor opvolging.

SELECT P.persoonId,
       P.naam
FROM dbo.Persoon P
INNER JOIN dbo.Aanmelding AM
    ON P.persoonId = AM.persoonId
WHERE AM.status = 'wachtlijst'

UNION

SELECT P.persoonId,
       P.naam
FROM dbo.Persoon P
INNER JOIN dbo.Aanmelding AM
    ON P.persoonId = AM.persoonId
INNER JOIN dbo.Betaling B
    ON AM.aanmeldingId = B.aanmeldingId
WHERE B.betaalstatus = 'mislukt'

ORDER BY persoonId;

GO
