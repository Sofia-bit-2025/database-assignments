USE CampusEventDesk_Opdracht3;
GO

--  Gepubliceerde activiteiten zonder momenten.

SELECT
    A.activiteitId,
    A.code,
    A.titel
FROM dbo.Activiteit AS A
LEFT JOIN dbo.ActiviteitMoment AS M
    ON A.activiteitId = M.activiteitId
WHERE A.publicatieStatus = 'gepubliceerd'
GROUP BY A.activiteitId, A.code, A.titel
HAVING COUNT(M.momentId) = 0;
GO

-- Activiteiten zonder categorie.


SELECT
    A.activiteitId,
    A.code,
    A.titel
FROM dbo.Activiteit AS A
LEFT JOIN dbo.ActiviteitCategorie AS AC
    ON A.activiteitId = AC.activiteitId
GROUP BY A.activiteitId, A.code, A.titel
HAVING COUNT(AC.categorieId) = 0;
GO

--  Ongeldige meerdaagse trainingen.


SELECT
    A.activiteitId,
    A.code,
    AV.naam AS activiteitsvorm,
    COUNT(DISTINCT CONVERT(date, M.startDatumTijd)) AS verschillendeStartdatums
FROM dbo.Activiteit AS A
INNER JOIN dbo.Activiteitsvorm AS AV
    ON A.activiteitsvormId = AV.activiteitsvormId
LEFT JOIN dbo.ActiviteitMoment AS M
    ON A.activiteitId = M.activiteitId
WHERE A.publicatieStatus = 'gepubliceerd'
  AND AV.naam = N'meerdaagse training'
GROUP BY A.activiteitId, A.code, AV.naam
HAVING COUNT(DISTINCT CONVERT(date, M.startDatumTijd)) < 2;
GO

--  Capaciteitsoverschrijdingen.


SELECT
    A.activiteitId,
    A.code,
    A.capaciteit,
    COUNT(AM.aanmeldingId) AS actieveBezetting
FROM dbo.Activiteit AS A
LEFT JOIN dbo.Aanmelding AS AM
    ON A.activiteitId = AM.activiteitId
   AND AM.status IN ('bevestigd', 'betaling_in_afwachting')
GROUP BY A.activiteitId, A.code, A.capaciteit
HAVING COUNT(AM.aanmeldingId) > A.capaciteit;
GO

--  Ongeldige reserveringstijden.


SELECT
    AM.aanmeldingId,
    AM.status,
    AM.reserveringVervaltOp
FROM dbo.Aanmelding AS AM
WHERE AM.status = 'betaling_in_afwachting'
  AND (AM.reserveringVervaltOp IS NULL
       OR AM.reserveringVervaltOp <= CAST(AM.aanmelddatum AS DATETIME2(0)));
GO

-- Gegevensbehoud van de geselecteerde testset.


IF DB_ID(N'CampusEventDesk_Opdracht2') IS NULL
   OR OBJECT_ID(
       N'CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie',
       N'U'
   ) IS NULL
BEGIN
    THROW 51000, N'Originele registratietabel ontbreekt.', 1;
END;
GO

WITH Origineel AS (
    SELECT R.aanmeldingId, R.persoonId, R.activiteitId,
           R.aanmelddatum, R.status, R.deelnamevormId,
           R.betalingId, R.betaalstatus
    FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
    WHERE R.aanmeldingId IS NOT NULL
      AND R.aanmeldingId NOT IN (
          'AM002', 'AM003', 'AM004', 'AM005',
          'AM006', 'AM007', 'AM009', 'AM010', 'AM016', 'AM017', 'AM018'
      )
), Genormaliseerd AS (
    SELECT AM.aanmeldingId, AM.persoonId, AM.activiteitId,
           AM.aanmelddatum, AM.status, AM.deelnamevormId,
           B.betalingId, B.betaalstatus
    FROM dbo.Aanmelding AS AM
    LEFT JOIN dbo.Betaling AS B
        ON AM.aanmeldingId = B.aanmeldingId
)
SELECT
    (SELECT COUNT(*) FROM (
        SELECT * FROM Origineel EXCEPT SELECT * FROM Genormaliseerd
    ) AS Ontbreekt) AS ontbreektInOpdracht3,
    (SELECT COUNT(*) FROM (
        SELECT * FROM Genormaliseerd EXCEPT SELECT * FROM Origineel
    ) AS Extra) AS ontbreektInOpdracht2,
    CASE WHEN NOT EXISTS (
        SELECT * FROM Origineel EXCEPT SELECT * FROM Genormaliseerd
    ) AND NOT EXISTS (
        SELECT * FROM Genormaliseerd EXCEPT SELECT * FROM Origineel
    ) THEN 'PASS' ELSE 'FAIL' END AS resultaat;
GO

-- Aantal records per tabel
SELECT T.name AS tabel, SUM(P.rows) AS aantalRecords
FROM sys.tables T JOIN sys.partitions P
ON T.object_id = P.object_id
WHERE P.index_id IN (0, 1)
GROUP BY T.name
ORDER BY T.name;
GO
