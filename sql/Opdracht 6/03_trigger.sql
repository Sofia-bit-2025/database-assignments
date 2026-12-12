USE [CampusEventDesk_Opdracht6];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Oude trigger verwijderd
DROP TRIGGER IF EXISTS dbo.TR_Aanmelding_BevestigingBetaling;
GO

-- Capaciteitsoverschrijding voorkomen
CREATE OR ALTER TRIGGER dbo.TR_Aanmelding_Capaciteit
ON dbo.Aanmelding
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT A.activiteitId
        FROM Activiteit A
        JOIN Aanmelding AM
        ON A.activiteitId = AM.activiteitId
        WHERE A.activiteitId IN (SELECT activiteitId FROM inserted)
        AND AM.status IN ('bevestigd', 'betaling_in_afwachting')
        GROUP BY A.activiteitId, A.capaciteit
        HAVING COUNT(AM.aanmeldingId) > A.capaciteit
    )
    BEGIN
        RAISERROR ('De capaciteit van de activiteit wordt overschreden.', 16, 1);
        ROLLBACK;
        RETURN;
    END;
END;
GO

-- Controle triggers
SELECT name AS triggerNaam, OBJECT_NAME(parent_id) AS tabel, is_disabled
FROM sys.triggers
ORDER BY name;
GO
