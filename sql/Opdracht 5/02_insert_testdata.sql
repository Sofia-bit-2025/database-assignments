USE [CampusEventDesk_Opdracht5];
GO

SET QUOTED_IDENTIFIER ON;
GO

SET XACT_ABORT ON;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    -- Controleren of de tabellen leeg zijn
    IF EXISTS (SELECT 1 FROM dbo.Locatie)
       OR EXISTS (SELECT 1 FROM dbo.Activiteitsvorm)
       OR EXISTS (SELECT 1 FROM dbo.DeelnameVorm)
       OR EXISTS (SELECT 1 FROM dbo.Persoon)
       OR EXISTS (SELECT 1 FROM dbo.ContactKanaal)
       OR EXISTS (SELECT 1 FROM dbo.Activiteit)
       OR EXISTS (SELECT 1 FROM dbo.ActiviteitMoment)
       OR EXISTS (SELECT 1 FROM dbo.Aanmelding)
       OR EXISTS (SELECT 1 FROM dbo.Betaling)
    BEGIN
        ;THROW 51001,
            N'Er staan al records in de tabellen.',
            1;
    END;

    -- 1 Testdata Locatie

    INSERT INTO dbo.Locatie
        (locatieId, aanduiding)
    VALUES
        (N'L02', N'Aula'),
        (N'L04', N'Innovatielab');

    -- 2 Testdata Activiteitsvorm

    INSERT INTO dbo.Activiteitsvorm
        (activiteitsvormId, naam)
    VALUES
        (N'AV02', N'gastlezing'),
        (N'AV04', N'hybride bijeenkomst');

    -- 3 Testdata DeelnameVorm

    INSERT INTO dbo.DeelnameVorm
        (deelnamevormId, naam)
    VALUES
        (N'DV01', N'gratis'),
        (N'DV03', N'betaald');

    -- 4 Testdata Persoon

    INSERT INTO dbo.Persoon
        (persoonId, naam, typeDeelnemer, studentnummer,
         medewerkernummer, externeOrganisatieNaam)
    VALUES
        (N'P001', N'Nora de Vries', N'StudentDeelnemer',
         N'S26001', NULL, NULL),

        (N'P005', N'Lisa de Boer', N'MedewerkerDeelnemer',
         NULL, N'M26002', NULL),

        (N'P006', N'Noah Peters', N'ExterneDeelnemer',
         NULL, NULL, N'DataCo');

    -- 5 Testdata Activiteit
    -- DEFAULT vult publicatieStatus in met concept.
    INSERT INTO dbo.Activiteit
        (activiteitId, code, titel, beschrijving, capaciteit,
         publicatieStatus, locatieId, activiteitsvormId,
         vervolgActiviteitId)
    VALUES
        (N'A02', N'EVT002', N'Onderzoeksgastlezing',
         N'Gastlezing over praktijkgericht onderzoek',
         80, DEFAULT, N'L02', N'AV02', NULL),

        (N'A04', N'EVT004', N'Hybride AI-sessie',
         N'Hybride bijeenkomst over AI in onderwijs en onderzoek',
         2, DEFAULT, N'L04', N'AV04', NULL);

    -- 6 Testdata ActiviteitMoment

    INSERT INTO dbo.ActiviteitMoment
        (momentId, startDatumTijd, eindDatumTijd, activiteitId)
    VALUES

        (N'M02', N'2026-11-15T14:00:00',
         N'2026-11-15T16:00:00', N'A02'),

        (N'M06', N'2026-12-01T10:00:00',
         N'2026-12-01T13:00:00', N'A04');

    -- Publiceren nadat de activiteitmomenten zijn toegevoegd

    UPDATE dbo.Activiteit
    SET publicatieStatus = 'gepubliceerd'
    WHERE activiteitId IN
    (
        'A02', 'A04'
    );

    -- 7 Testdata Aanmelding

    INSERT INTO dbo.Aanmelding
        (aanmeldingId, aanmelddatum, status, reserveringVervaltOp,
         persoonId, activiteitId, deelnamevormId)
    VALUES

        (N'AM011', N'2026-09-30', N'bevestigd', NULL,
         N'P001', N'A04', N'DV01'),

        (N'AM012', N'2026-10-01', N'bevestigd', NULL,
         N'P005', N'A04', N'DV03'),

        (N'AM016', N'2026-10-04', N'geannuleerd', NULL,
         N'P006', N'A02', N'DV03');

    -- 8 Testdata Betaling
    INSERT INTO dbo.Betaling
        (betalingId, aanmeldingId, betaalstatus)
    VALUES
        (N'B008', N'AM012', N'betaald'),
        (N'B010', N'AM016', N'mislukt');

    -- 9 Testdata ContactKanaal
    INSERT INTO dbo.ContactKanaal
        (contactkanaalId, soort, waarde, persoonId)
    VALUES
        (N'CK01', N'e-mail', N'nora.devries@example.nl', N'P001'),
        (N'CK02', N'telefoon', N'0611111111', N'P001');


    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    ;THROW;
END CATCH;
GO
