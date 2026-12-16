USE [CampusEventDesk_Opdracht6];
GO

SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET IMPLICIT_TRANSACTIONS OFF;
SET XACT_ABORT ON;

-- testuitgangssituatie herstelld
BEGIN TRANSACTION;

DELETE FROM Betaling
WHERE betalingId = 'B012' AND aanmeldingId = 'AM019';

DELETE FROM Aanmelding
WHERE aanmeldingId = 'AM019'
AND persoonId = 'P006' AND activiteitId = 'A02';

COMMIT;
GO

-- controle beginsituatie
SELECT *
FROM vw_AanmeldingBetaling
ORDER BY aanmeldingId;

SELECT (SELECT COUNT(*) FROM Aanmelding) AS aantalAanmeldingen,
       (SELECT COUNT(*) FROM Betaling) AS aantalBetalingen,
       @@TRANCOUNT AS openstaandeTransacties;
GO

-- test 2 Procedure faalt
-- verwacht fout 2627, ROLLBACK en AM019 afwezig.

PRINT 'Test 2 - Voor ROLLBACK';

SELECT *
FROM vw_AanmeldingBetaling
WHERE aanmeldingId IN ('AM012', 'AM016', 'AM019')
ORDER BY aanmeldingId;
GO

EXEC dbo.OpnieuwAanmeldenEnBetalen
    @oudeAanmeldingId = 'AM016',
    @nieuweAanmeldingId = 'AM019',
    @betalingId = 'B008',
    @persoonId = 'P006',
    @activiteitId = 'A02',
    @deelnamevormId = 'DV03';
GO

PRINT 'Test 2 - Na ROLLBACK';

SELECT *
FROM vw_AanmeldingBetaling
WHERE aanmeldingId IN ('AM012', 'AM016', 'AM019')
ORDER BY aanmeldingId;

SELECT (SELECT COUNT(*) FROM Aanmelding) AS aantalAanmeldingen,
       (SELECT COUNT(*) FROM Betaling) AS aantalBetalingen,
       @@TRANCOUNT AS openstaandeTransacties;
GO

-- test 1 Procedure slaagt
-- verwacht commit, AM019 bevestigd en B012 betaald.

PRINT 'Test 1 - Voor COMMIT';

SELECT *
FROM vw_AanmeldingBetaling
WHERE aanmeldingId IN ('AM016', 'AM019')
ORDER BY aanmeldingId;
GO

EXEC dbo.OpnieuwAanmeldenEnBetalen
    @oudeAanmeldingId = 'AM016',
    @nieuweAanmeldingId = 'AM019',
    @betalingId = 'B012',
    @persoonId = 'P006',
    @activiteitId = 'A02',
    @deelnamevormId = 'DV03';
GO

PRINT 'Test 1 - Na COMMIT';

SELECT *
FROM vw_AanmeldingBetaling
WHERE aanmeldingId IN ('AM016', 'AM019')
ORDER BY aanmeldingId;

SELECT (SELECT COUNT(*) FROM Aanmelding) AS aantalAanmeldingen,
       (SELECT COUNT(*) FROM Betaling) AS aantalBetalingen,
       @@TRANCOUNT AS openstaandeTransacties;
GO

-- test 3 trigger staat geldige wijziging toe
-- verwacht AM014 bevestigd bij A05, bezetting 1 van 20.

PRINT 'Test 3 - Voor UPDATE';

SELECT *
FROM vw_AanmeldingBetaling
WHERE aanmeldingId = 'AM014';

SELECT A.activiteitId, A.capaciteit, COUNT(AM.aanmeldingId) AS bezetting
FROM Activiteit A
LEFT JOIN Aanmelding AM
ON A.activiteitId = AM.activiteitId
AND AM.status IN ('bevestigd', 'betaling_in_afwachting')
WHERE A.activiteitId IN ('A04', 'A05')
GROUP BY A.activiteitId, A.capaciteit;

UPDATE Aanmelding
SET activiteitId = 'A05', status = 'bevestigd'
WHERE aanmeldingId = 'AM014';

PRINT 'Test 3 - Na UPDATE';

SELECT *
FROM vw_AanmeldingBetaling
WHERE aanmeldingId = 'AM014';

SELECT A.activiteitId, A.capaciteit, COUNT(AM.aanmeldingId) AS bezetting
FROM Activiteit A
LEFT JOIN Aanmelding AM
ON A.activiteitId = AM.activiteitId
AND AM.status IN ('bevestigd', 'betaling_in_afwachting')
WHERE A.activiteitId IN ('A04', 'A05')
GROUP BY A.activiteitId, A.capaciteit;
GO

-- Uitgangssituatie herstelld voor test 4
UPDATE Aanmelding
SET activiteitId = 'A04', status = 'wachtlijst'
WHERE aanmeldingId = 'AM014';

SELECT *
FROM vw_AanmeldingBetaling
WHERE aanmeldingId = 'AM014';
GO

-- test 4 trigger weigert multi row update
-- verwachting->capaciteitsoverschrijding en beide rijen ongewijzigd blijven.

PRINT 'Test 4 - Voor UPDATE';

SELECT *
FROM vw_AanmeldingBetaling
WHERE aanmeldingId IN ('AM011', 'AM014')
ORDER BY aanmeldingId;

SELECT A.activiteitId, A.capaciteit, COUNT(AM.aanmeldingId) AS bezetting
FROM Activiteit A
JOIN Aanmelding AM
ON A.activiteitId = AM.activiteitId
WHERE A.activiteitId = 'A04'
AND AM.status IN ('bevestigd', 'betaling_in_afwachting')
GROUP BY A.activiteitId, A.capaciteit;
GO

UPDATE Aanmelding
SET status = 'bevestigd', aanmelddatum = '2026-10-04'
WHERE aanmeldingId IN ('AM011', 'AM014');
GO

PRINT 'Test 4 - Na UPDATE';

SELECT *
FROM vw_AanmeldingBetaling
WHERE aanmeldingId IN ('AM011', 'AM014')
ORDER BY aanmeldingId;

SELECT A.activiteitId, A.capaciteit, COUNT(AM.aanmeldingId) AS bezetting
FROM Activiteit A
JOIN Aanmelding AM
ON A.activiteitId = AM.activiteitId
WHERE A.activiteitId = 'A04'
AND AM.status IN ('bevestigd', 'betaling_in_afwachting')
GROUP BY A.activiteitId, A.capaciteit;
GO

