-- Aanvullende testdata Opdracht 5
USE [CampusEventDesk_Opdracht5];
GO

SET QUOTED_IDENTIFIER ON;
GO

    INSERT INTO dbo.Aanmelding
        (aanmeldingId, aanmelddatum, status, reserveringVervaltOp,
         persoonId, activiteitId, deelnamevormId)
    VALUES
        (N'AM014', N'2026-10-03', N'wachtlijst', NULL,
         N'P006', N'A04', N'DV01');

GO

-- Extra testdata CASE, UNION en transacties
SET XACT_ABORT ON;

BEGIN TRANSACTION;

-- Activiteitsvorm toevoegen
INSERT INTO dbo.Activiteitsvorm (activiteitsvormId, naam)
VALUES ('AV05', N'workshop');

-- Activiteit toevoegen als concept
INSERT INTO dbo.Activiteit (activiteitId, code, titel, beschrijving, capaciteit, publicatieStatus, locatieId, activiteitsvormId, vervolgActiviteitId)
VALUES ('A05', 'EVT005', N'SQL-workshop', N'Praktische workshop over SQL en databases', 20, 'concept', 'L04', 'AV05', NULL);

-- Activiteitmoment toevoegen
INSERT INTO dbo.ActiviteitMoment (momentId, startDatumTijd, eindDatumTijd, activiteitId)
VALUES ('M07', '2027-01-15T10:00:00', '2027-01-15T12:00:00', 'A05');

-- Activiteit publiceren
UPDATE dbo.Activiteit
SET publicatieStatus = 'gepubliceerd'
WHERE activiteitId = 'A05';

-- Contactgegevens Lisa aanvullen
INSERT INTO dbo.ContactKanaal (contactkanaalId, soort, waarde, persoonId)
VALUES ('CK03', N'e-mail', N'lisa.deboer@example.nl', 'P005');

COMMIT TRANSACTION;
GO

-- Extra testdata betaalstatussen
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

-- Aanmeldingen toevoegen
INSERT INTO dbo.Aanmelding (aanmeldingId, aanmelddatum, status, reserveringVervaltOp, persoonId, activiteitId, deelnamevormId)
VALUES
    ('AM020', '2026-10-25', 'betaling_in_afwachting', '2026-10-26T17:00:00', 'P001', 'A02', 'DV03'),
    ('AM021', '2026-10-25', 'geannuleerd', NULL, 'P005', 'A02', 'DV03');

-- Betalingen toevoegen
INSERT INTO dbo.Betaling (betalingId, aanmeldingId, betaalstatus)
VALUES
    ('B013', 'AM020', 'in_behandeling'),
    ('B014', 'AM021', 'terugbetaald');

COMMIT TRANSACTION;
GO

-- Deelnamevorm early bird toevoegen
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

INSERT INTO dbo.DeelnameVorm (deelnamevormId, naam)
VALUES ('DV02', N'early bird');

UPDATE dbo.Aanmelding
SET deelnamevormId = 'DV02'
WHERE aanmeldingId = 'AM012'
AND deelnamevormId = 'DV03';

COMMIT TRANSACTION;
GO

-- Extra testdata UNION capaciteitscontrolelijst
-- Doel: vol zonder wachtlijst, wachtlijst zonder vol, en vol met wachtlijst (A04).
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

-- Volle activiteit zonder wachtlijst (capaciteit 1)
INSERT INTO dbo.Activiteit (activiteitId, code, titel, beschrijving, capaciteit, publicatieStatus, locatieId, activiteitsvormId, vervolgActiviteitId)
VALUES ('A06', 'EVT006', N'Korte demo-sessie', N'Demo met beperkte capaciteit voor UNION-controle', 1, 'concept', 'L04', 'AV05', NULL);

INSERT INTO dbo.ActiviteitMoment (momentId, startDatumTijd, eindDatumTijd, activiteitId)
VALUES ('M08', '2027-02-01T09:00:00', '2027-02-01T09:30:00', 'A06');

UPDATE dbo.Activiteit
SET publicatieStatus = 'gepubliceerd'
WHERE activiteitId = 'A06';

INSERT INTO dbo.Aanmelding (aanmeldingId, aanmelddatum, status, reserveringVervaltOp, persoonId, activiteitId, deelnamevormId)
VALUES
    ('AM022', '2026-10-26', 'bevestigd', NULL, 'P006', 'A06', 'DV01'),
    ('AM023', '2026-10-26', 'wachtlijst', NULL, 'P005', 'A02', 'DV01');

COMMIT TRANSACTION;
GO
