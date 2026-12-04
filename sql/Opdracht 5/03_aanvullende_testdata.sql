-- Aanvullende testdata Opdracht 5
USE [CampusEventDesk_Opdracht5];
GO

    INSERT INTO dbo.Aanmelding
        (aanmeldingId, aanmelddatum, status, reserveringVervaltOp,
         persoonId, activiteitId, deelnamevormId)
    VALUES
        (N'AM014', N'2026-10-03', N'wachtlijst', NULL,
         N'P006', N'A04', N'DV01');

GO
