-- Conditionele SQL queries

USE [CampusEventDesk_Opdracht5];
GO

-- COALESCE

-- 1 Contactoverzicht
SELECT P.naam, C.soort, COALESCE(C.waarde, 'Geen contactgegevens') AS contact
FROM Persoon P
LEFT JOIN ContactKanaal C
ON P.persoonId = C.persoonId;

-- 2 Betaaloverzicht
SELECT A.aanmeldingId, A.status, COALESCE(B.betaalstatus, 'Geen betaling geregistreerd') AS betaalstatus
FROM Aanmelding A
LEFT JOIN Betaling B
ON A.aanmeldingId = B.aanmeldingId;

-- 3 Deelnemerskenmerk
SELECT naam, typeDeelnemer, COALESCE(studentnummer, medewerkernummer, externeOrganisatieNaam) AS deelnemerskenmerk
FROM Persoon;

GO

-- IIF

-- 4 Contactcontrole
SELECT naam, IIF(persoonId IN (SELECT persoonId FROM ContactKanaal), 'Aanwezig', 'Ontbreekt') AS contactstatus
FROM Persoon;

-- 5 Betaalcontrole
SELECT betalingId, aanmeldingId, betaalstatus, IIF(betaalstatus = 'betaald', 'Ja', 'Nee') AS isBetaald
FROM Betaling;

-- 6 Annuleringscontrole
SELECT aanmeldingId, status, IIF(status = 'geannuleerd', 'Ja', 'Nee') AS isGeannuleerd
FROM Aanmelding;

-- 7 Aantal aanmeldingen
SELECT P.naam, IIF(COUNT(A.aanmeldingId) > 1, 'Meerdere aanmeldingen', CAST(COUNT(A.aanmeldingId) AS VARCHAR(10))) AS aantal_aanmeldingen
FROM Persoon P
LEFT JOIN Aanmelding A
ON P.persoonId = A.persoonId
GROUP BY P.persoonId, P.naam;

GO

-- CASE

-- 8 Capaciteitscontrole
SELECT A.titel, A.capaciteit, COUNT(AM.aanmeldingId) AS bezetting, CASE
    WHEN COUNT(AM.aanmeldingId) >= A.capaciteit THEN N'Volgeboekt'
    WHEN COUNT(AM.aanmeldingId) = 0 THEN N'Geen bezetting'
    ELSE N'Plaats beschikbaar'
END AS capaciteitsstatus
FROM Activiteit A
LEFT JOIN Aanmelding AM
ON A.activiteitId = AM.activiteitId
AND AM.status IN ('bevestigd', 'betaling_in_afwachting')
GROUP BY A.activiteitId, A.titel, A.capaciteit
ORDER BY A.activiteitId;

-- 9 Betalingscontrole
SELECT AM.aanmeldingId, B.betaalstatus, CASE
    WHEN B.betaalstatus = 'betaald' THEN N'Betaling voltooid'
    WHEN B.betaalstatus = 'mislukt' THEN N'Betaling mislukt'
    WHEN B.betaalstatus = 'in_behandeling' THEN N'Betaling wordt verwerkt'
    WHEN B.betaalstatus = 'terugbetaald' THEN N'Betaling teruggeboekt'
    WHEN B.betalingId IS NULL THEN N'Geen betaling geregistreerd'
    ELSE N'Status onbekend'
END AS betaalinformatie
FROM Aanmelding AM
LEFT JOIN Betaling B
ON AM.aanmeldingId = B.aanmeldingId
ORDER BY AM.aanmeldingId;

-- 10 Bereikbaarheid
SELECT P.naam, COUNT(DISTINCT C.soort) AS aantalContactsoorten, CASE
    WHEN COUNT(DISTINCT C.soort) = 0 THEN N'Geen contactmogelijkheden'
    WHEN COUNT(DISTINCT C.soort) = 1 THEN N'Een contactmogelijkheid'
    ELSE N'Meerdere contactmogelijkheden'
END AS bereikbaarheid
FROM Persoon P
LEFT JOIN ContactKanaal C
ON P.persoonId = C.persoonId
GROUP BY P.persoonId, P.naam
ORDER BY P.persoonId;

GO
