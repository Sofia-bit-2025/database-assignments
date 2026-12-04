-- Conditionele SQL queries

USE [CampusEventDesk_Opdracht5];
GO

-- 1 Geef van iedere persoon het e mailadres.

SELECT P.persoonId,
       P.naam,
       COALESCE(C.waarde, N'Geen e-mailadres') AS emailadres
FROM dbo.Persoon P
LEFT JOIN dbo.ContactKanaal C
    ON P.persoonId = C.persoonId
    AND C.soort = N'e-mail'
ORDER BY P.persoonId;

-- 2 Geef van iedere persoon het telefoonnummer.

SELECT P.persoonId,
       P.naam,
       COALESCE(C.waarde, N'Geen telefoonnummer') AS telefoonnummer
FROM dbo.Persoon P
LEFT JOIN dbo.ContactKanaal C
    ON P.persoonId = C.persoonId
    AND C.soort = N'telefoon'
ORDER BY P.persoonId;

GO

-- 3 Geef per activiteit aan of er nog plaatsen beschikbaar zijn.

SELECT A.activiteitId,
       A.titel,
       A.capaciteit,
       COUNT(AM.aanmeldingId) AS aantalBezettePlaatsen,
       IIF(COUNT(AM.aanmeldingId) >= A.capaciteit,
           N'Volgeboekt', N'Beschikbaar') AS beschikbaarheid
FROM dbo.Activiteit A
LEFT JOIN dbo.Aanmelding AM
    ON A.activiteitId = AM.activiteitId
    AND AM.status IN ('bevestigd', 'betaling_in_afwachting')
GROUP BY A.activiteitId, A.titel, A.capaciteit
ORDER BY A.activiteitId;

-- 4 Geef per aanmelding aan of de deelname gratis of betaald is.

SELECT AM.aanmeldingId,
       DV.naam AS deelnamevorm,
       IIF(DV.naam = N'gratis',
           N'Gratis deelname', N'Betaalde deelname') AS categorie
FROM dbo.Aanmelding AM
INNER JOIN dbo.DeelnameVorm DV
    ON AM.deelnamevormId = DV.deelnamevormId
ORDER BY AM.aanmeldingId;

GO

-- 5 Classificeer de status van iedere aanmelding.

SELECT AM.aanmeldingId,
       AM.status,
       CASE
           WHEN AM.status = 'wachtlijst'
               THEN N'Op wachtlijst'
           WHEN AM.status = 'betaling_in_afwachting'
               THEN N'Wacht op betaling'
           WHEN AM.status = 'bevestigd'
               THEN N'Definitief aangemeld'
           WHEN AM.status = 'geannuleerd'
               THEN N'Geannuleerd'
           ELSE N'Status onbekend'
       END AS aanmeldinformatie
FROM dbo.Aanmelding AM
ORDER BY AM.aanmeldingId;

-- 6 Classificeer de betaalstatus van iedere aanmelding.

SELECT AM.aanmeldingId,
       B.betalingId,
       B.betaalstatus,
       CASE
           WHEN B.betaalstatus = 'betaald'
               THEN N'Betaling voltooid'
           WHEN B.betaalstatus = 'mislukt'
               THEN N'Betaling mislukt'
           WHEN B.betaalstatus = 'in_behandeling'
               THEN N'Betaling wordt verwerkt'
           WHEN B.betaalstatus = 'terugbetaald'
               THEN N'Betaling teruggeboekt'
           WHEN B.betalingId IS NULL
               THEN N'Geen betaling geregistreerd'
           ELSE N'Status onbekend'
       END AS betaalinformatie
FROM dbo.Aanmelding AM
LEFT JOIN dbo.Betaling B
    ON AM.aanmeldingId = B.aanmeldingId
ORDER BY AM.aanmeldingId;

GO
