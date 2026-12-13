
USE CampusEventDesk_Opdracht3;
GO

-- Vraag 1:
-- Welke deelnemers hebben zich voor welke activiteiten aangemeld
-- en wat is hun aanmeldstatus?
SELECT AM.aanmeldingId, P.persoonId, P.naam AS deelnemer, A.activiteitId, A.code AS activiteitCode,
       A.titel AS activiteit, AM.aanmelddatum, AM.status
FROM Aanmelding AM
JOIN Persoon P
    ON AM.persoonId = P.persoonId
JOIN Activiteit A
    ON AM.activiteitId = A.activiteitId
ORDER BY AM.aanmeldingId;
GO

-- Vraag 2:
-- Welke deelnamevorm hoort bij iedere aanmelding?
SELECT AM.aanmeldingId, P.naam AS deelnemer, A.code AS activiteitCode, A.titel AS activiteit,
       DV.naam AS deelnamevorm, AM.status
FROM Aanmelding AM
JOIN Persoon P
    ON AM.persoonId = P.persoonId
JOIN Activiteit A
    ON AM.activiteitId = A.activiteitId
JOIN DeelnameVorm DV
    ON AM.deelnamevormId = DV.deelnamevormId
ORDER BY AM.aanmeldingId;
GO

-- Vraag 3:
-- Welke activiteiten hebben geplande momenten
-- en wat zijn de locatie vorm en begin en eindtijd ervan?
SELECT A.code AS activiteitCode, A.titel AS activiteit, L.aanduiding AS locatie, AV.naam AS
       activiteitsvorm, M.momentId, M.startDatumTijd, M.eindDatumTijd
FROM Activiteit A
JOIN Locatie L
    ON A.locatieId = L.locatieId
JOIN Activiteitsvorm AV
    ON A.activiteitsvormId = AV.activiteitsvormId
JOIN ActiviteitMoment M
    ON A.activiteitId = M.activiteitId
ORDER BY A.code, M.startDatumTijd, M.momentId;
GO

-- Vraag 4:
-- Welke activiteiten hebben aanmeldingen
-- inclusief activiteiten waar  niemand is voor aangemeld?
SELECT A.code AS activiteitCode, A.titel AS activiteit, A.publicatieStatus, AM.aanmeldingId,
       AM.status AS aanmeldStatus
FROM Activiteit A
LEFT JOIN Aanmelding AM
    ON A.activiteitId = AM.activiteitId
ORDER BY A.code, AM.aanmeldingId;
GO

-- Vraag 5:
-- Welke aanmeldingen hebben wel of geen betaling
-- en wat is de betaalstatus?
SELECT AM.aanmeldingId, P.naam AS deelnemer, A.code AS activiteitCode, A.titel AS activiteit,
       DV.naam AS deelnamevorm, AM.status AS aanmeldStatus, B.betalingId, B.betaalstatus
FROM Aanmelding AM
JOIN Persoon P
    ON AM.persoonId = P.persoonId
JOIN Activiteit A
    ON AM.activiteitId = A.activiteitId
JOIN DeelnameVorm DV
    ON AM.deelnamevormId = DV.deelnamevormId
LEFT JOIN Betaling B
    ON AM.aanmeldingId = B.aanmeldingId
ORDER BY AM.aanmeldingId;
GO

-- Vraag 6:
-- Welke activiteiten hebben een vervolgactiviteit
-- en welke activiteit is dat?
SELECT O.code AS oorspronkelijkeCode, O.titel AS oorspronkelijkeActiviteit, V.code AS vervolgCode,
       V.titel AS vervolgactiviteit
FROM Activiteit O
JOIN Activiteit V
    ON O.vervolgActiviteitId = V.activiteitId
ORDER BY O.code, V.code;
GO

-- Vraag 7:
-- Hoeveel aanmeldpogingen zijn er per activiteit
-- inclusief activiteiten zonder aanmeldingen?
SELECT A.code AS activiteitCode, A.titel AS activiteit, COUNT(AM.aanmeldingId) AS
       aantalAanmeldpogingen
FROM Activiteit A
LEFT JOIN Aanmelding AM
    ON A.activiteitId = AM.activiteitId
GROUP BY A.activiteitId, A.code, A.titel
ORDER BY A.code;
GO

-- vraag 8:
-- Welke deelnamevormen hebben meer dan drie aanmeldpogingen
-- en hoeveel aanmeldpogingen zijn dat?
SELECT DV.deelnamevormId, DV.naam AS deelnamevorm, COUNT(AM.aanmeldingId) AS aantalAanmeldpogingen
FROM DeelnameVorm DV
JOIN Aanmelding AM
    ON DV.deelnamevormId = AM.deelnamevormId
GROUP BY DV.deelnamevormId, DV.naam
HAVING COUNT(AM.aanmeldingId) > 3
ORDER BY aantalAanmeldpogingen DESC, DV.deelnamevormId;
GO
