USE [CampusEventDesk_Opdracht4];
GO

-- 1  Subselect WHERE IN
-- Welke activiteiten hebben minimaal één aanmelding?

SELECT
    A.activiteitId,
    A.code,
    A.titel
FROM dbo.Activiteit AS A
WHERE A.activiteitId IN
(
    SELECT AM.activiteitId
    FROM dbo.Aanmelding AS AM
)
ORDER BY A.activiteitId;
GO

-- 2 Subselect WHERE NOT IN
-- Welke activiteiten hebben geen bevestigde aanmeldingen?

SELECT
    A.activiteitId,
    A.code,
    A.titel
FROM dbo.Activiteit AS A
WHERE A.activiteitId NOT IN
(
    SELECT AM.activiteitId
    FROM dbo.Aanmelding AS AM
    WHERE AM.activiteitId IS NOT NULL AND AM.status = 'bevestigd'
)
ORDER BY A.activiteitId;
GO

-- 3 Subselect FROM en COALESCE
-- Hoeveel aanmeldingen heeft iedere activiteit?

SELECT
    A.activiteitId,
    A.code,
    A.titel,
    COALESCE(T.aantalAanmeldingen, 0) AS aantalAanmeldingen
FROM dbo.Activiteit AS A
LEFT JOIN
(
    SELECT
        AM.activiteitId,
        COUNT(*) AS aantalAanmeldingen
    FROM dbo.Aanmelding AS AM
    GROUP BY AM.activiteitId
) AS T
    ON T.activiteitId = A.activiteitId
ORDER BY A.activiteitId;
GO

-- 4 Scalar subselect SELECT
-- Hoeveel geplande momenten heeft iedere activiteit?

SELECT
    A.activiteitId,
    A.code,
    A.titel,
    (
        SELECT COUNT(*)
        FROM dbo.ActiviteitMoment AS M
        WHERE M.activiteitId = A.activiteitId
    ) AS aantalMomenten
FROM dbo.Activiteit AS A
ORDER BY A.activiteitId;
GO

-- 5Scalar subselect WHERE
-- Welke activiteiten hebben een bovengemiddelde capaciteit?

SELECT
    A.activiteitId,
    A.code,
    A.titel,
    A.capaciteit
FROM dbo.Activiteit AS A
WHERE A.capaciteit >
(
    SELECT AVG(CAST(A2.capaciteit AS DECIMAL(10,2)))
    FROM dbo.Activiteit AS A2
)
ORDER BY A.capaciteit DESC;
GO

-- 6 Gecorreleerde subselect EXISTS
-- Welke personen hebben minimaal één betaalde betaling?

SELECT
    P.persoonId,
    P.naam
FROM dbo.Persoon AS P
WHERE EXISTS
(
    SELECT 1
    FROM dbo.Aanmelding AS AM
    INNER JOIN dbo.Betaling AS B
        ON B.aanmeldingId = AM.aanmeldingId
    WHERE AM.persoonId = P.persoonId
      AND B.betaalstatus = 'betaald'
)
ORDER BY P.persoonId;
GO
