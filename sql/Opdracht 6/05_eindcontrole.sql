USE [CampusEventDesk_Opdracht6];
GO

-- controle na uitvoering van alle tests
SELECT *
FROM vw_AanmeldingBetaling
ORDER BY aanmeldingId;

-- capaciteitscontrole
SELECT A.activiteitId, A.titel, A.capaciteit, COUNT(AM.aanmeldingId) AS bezetting
FROM Activiteit A
LEFT JOIN Aanmelding AM
ON A.activiteitId = AM.activiteitId
AND AM.status IN ('bevestigd', 'betaling_in_afwachting')
GROUP BY A.activiteitId, A.titel, A.capaciteit
ORDER BY A.activiteitId;

-- aantal records
SELECT (SELECT COUNT(*) FROM Aanmelding) AS aantalAanmeldingen,
       (SELECT COUNT(*) FROM Betaling) AS aantalBetalingen;
GO
