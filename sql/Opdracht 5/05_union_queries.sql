USE [CampusEventDesk_Opdracht5];
GO

-- 1 Deelnemersoverzicht
SELECT persoonId, naam, typeDeelnemer, studentnummer AS kenmerk
FROM Persoon
WHERE typeDeelnemer = 'StudentDeelnemer'

UNION ALL

SELECT persoonId, naam, typeDeelnemer, medewerkernummer
FROM Persoon
WHERE typeDeelnemer = 'MedewerkerDeelnemer'

UNION ALL

SELECT persoonId, naam, typeDeelnemer, externeOrganisatieNaam
FROM Persoon
WHERE typeDeelnemer = 'ExterneDeelnemer'
ORDER BY persoonId;

-- 2 Activiteitenoverzicht
SELECT A.activiteitId, A.titel, V.naam AS activiteitsvorm, A.capaciteit
FROM Activiteit A
JOIN Activiteitsvorm V
ON A.activiteitsvormId = V.activiteitsvormId
WHERE V.naam = 'gastlezing'

UNION ALL

SELECT A.activiteitId, A.titel, V.naam, A.capaciteit
FROM Activiteit A
JOIN Activiteitsvorm V
ON A.activiteitsvormId = V.activiteitsvormId
WHERE V.naam = 'hybride bijeenkomst'

UNION ALL

SELECT A.activiteitId, A.titel, V.naam, A.capaciteit
FROM Activiteit A
JOIN Activiteitsvorm V
ON A.activiteitsvormId = V.activiteitsvormId
WHERE V.naam = 'workshop'
ORDER BY activiteitId;

-- 3 Capaciteitscontrolelijst
SELECT A.activiteitId, A.titel, A.capaciteit
FROM Activiteit A
JOIN Aanmelding AM
ON A.activiteitId = AM.activiteitId
WHERE AM.status IN ('bevestigd', 'betaling_in_afwachting')
GROUP BY A.activiteitId, A.titel, A.capaciteit
HAVING COUNT(AM.aanmeldingId) >= A.capaciteit

UNION

SELECT A.activiteitId, A.titel, A.capaciteit
FROM Activiteit A
JOIN Aanmelding AM
ON A.activiteitId = AM.activiteitId
WHERE AM.status = 'wachtlijst'
ORDER BY activiteitId;

GO
