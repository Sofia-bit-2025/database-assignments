-- basis Opdracht 5 overgenomen uit Opdracht 4.
-- Eenmalig uitvoeren .

USE [master];
GO

IF DB_ID(N'CampusEventDesk_Opdracht5') IS NOT NULL
BEGIN
    THROW 51000, N'Database CampusEventDesk_Opdracht5 bestaat al.', 1;
END;
GO

CREATE DATABASE [CampusEventDesk_Opdracht5];
GO

USE [CampusEventDesk_Opdracht5];
GO

-- sessie instellingen voor de gefilterde unieke index.

SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

-- 1 Locatie

CREATE TABLE dbo.Locatie
(
    locatieId VARCHAR(10) NOT NULL,
    aanduiding NVARCHAR(100) NOT NULL,

    CONSTRAINT PK_Locatie
        PRIMARY KEY (locatieId)
);
GO

-- 2 Activiteitsvorm

CREATE TABLE dbo.Activiteitsvorm
(
    activiteitsvormId VARCHAR(10) NOT NULL,
    naam NVARCHAR(50) NOT NULL,

    CONSTRAINT PK_Activiteitsvorm
        PRIMARY KEY (activiteitsvormId),

    CONSTRAINT UQ_Activiteitsvorm_Naam
        UNIQUE (naam)
);
GO

-- 3 DeelnameVorm

CREATE TABLE dbo.DeelnameVorm
(
    deelnamevormId VARCHAR(10) NOT NULL,
    naam NVARCHAR(50) NOT NULL,

    CONSTRAINT PK_DeelnameVorm
        PRIMARY KEY (deelnamevormId),

    CONSTRAINT UQ_DeelnameVorm_Naam
        UNIQUE (naam)
);
GO

-- 4 Persoon

CREATE TABLE dbo.Persoon
(
    persoonId VARCHAR(10) NOT NULL,
    naam NVARCHAR(100) NOT NULL,
    typeDeelnemer VARCHAR(30) NOT NULL,
    studentnummer VARCHAR(20) NULL,
    medewerkernummer VARCHAR(20) NULL,
    externeOrganisatieNaam NVARCHAR(100) NULL,

    CONSTRAINT PK_Persoon
        PRIMARY KEY (persoonId),

    CONSTRAINT CK_Persoon_Subtype
        CHECK
        (
            (
                typeDeelnemer = 'StudentDeelnemer'
                AND studentnummer IS NOT NULL
                AND LEN(LTRIM(RTRIM(studentnummer))) > 0
                AND medewerkernummer IS NULL
                AND externeOrganisatieNaam IS NULL
            )
            OR
            (
                typeDeelnemer = 'MedewerkerDeelnemer'
                AND studentnummer IS NULL
                AND medewerkernummer IS NOT NULL
                AND LEN(LTRIM(RTRIM(medewerkernummer))) > 0
                AND externeOrganisatieNaam IS NULL
            )
            OR
            (
                typeDeelnemer = 'ExterneDeelnemer'
                AND studentnummer IS NULL
                AND medewerkernummer IS NULL
                AND externeOrganisatieNaam IS NOT NULL
                AND LEN(LTRIM(RTRIM(externeOrganisatieNaam))) > 0
            )
        )
);
GO

-- 5 Activiteit

CREATE TABLE dbo.Activiteit
(
    activiteitId VARCHAR(10) NOT NULL,
    code VARCHAR(20) NOT NULL,
    titel NVARCHAR(100) NOT NULL,
    beschrijving NVARCHAR(255) NOT NULL,
    capaciteit INT NOT NULL,
    publicatieStatus VARCHAR(20) NOT NULL
        CONSTRAINT DF_Activiteit_PublicatieStatus
        DEFAULT 'concept',
    locatieId VARCHAR(10) NOT NULL,
    activiteitsvormId VARCHAR(10) NOT NULL,
    vervolgActiviteitId VARCHAR(10) NULL,

    CONSTRAINT PK_Activiteit
        PRIMARY KEY (activiteitId),

    CONSTRAINT UQ_Activiteit_Code
        UNIQUE (code),

    CONSTRAINT CK_Activiteit_Capaciteit
        CHECK (capaciteit >= 0),

    CONSTRAINT CK_Activiteit_PublicatieStatus
        CHECK
        (
            publicatieStatus IN ('concept', 'gepubliceerd')
        ),

    CONSTRAINT FK_Activiteit_Locatie
        FOREIGN KEY (locatieId)
        REFERENCES dbo.Locatie (locatieId)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT FK_Activiteit_Activiteitsvorm
        FOREIGN KEY (activiteitsvormId)
        REFERENCES dbo.Activiteitsvorm (activiteitsvormId)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT FK_Activiteit_VervolgActiviteit
        FOREIGN KEY (vervolgActiviteitId)
        REFERENCES dbo.Activiteit (activiteitId)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT CK_Activiteit_GeenEigenVervolg
        CHECK
        (
            vervolgActiviteitId IS NULL
            OR vervolgActiviteitId <> activiteitId
        )
);
GO

-- 6 ActiviteitMoment

CREATE TABLE dbo.ActiviteitMoment
(
    momentId VARCHAR(10) NOT NULL,
    startDatumTijd DATETIME2(0) NOT NULL,
    eindDatumTijd DATETIME2(0) NOT NULL,
    activiteitId VARCHAR(10) NOT NULL,

    CONSTRAINT PK_ActiviteitMoment
        PRIMARY KEY (momentId),

    CONSTRAINT FK_ActiviteitMoment_Activiteit
        FOREIGN KEY (activiteitId)
        REFERENCES dbo.Activiteit (activiteitId)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT CK_ActiviteitMoment_Tijd
        CHECK (startDatumTijd < eindDatumTijd)
);
GO

-- 7 Aanmelding

CREATE TABLE dbo.Aanmelding
(
    aanmeldingId VARCHAR(10) NOT NULL,
    aanmelddatum DATE NOT NULL
        CONSTRAINT DF_Aanmelding_Aanmelddatum
        DEFAULT GETDATE(),
    status VARCHAR(30) NOT NULL,
    reserveringVervaltOp DATETIME2(0) NULL,
    persoonId VARCHAR(10) NOT NULL,
    activiteitId VARCHAR(10) NOT NULL,
    deelnamevormId VARCHAR(10) NOT NULL,

    CONSTRAINT PK_Aanmelding
        PRIMARY KEY (aanmeldingId),

    CONSTRAINT CK_Aanmelding_Status
        CHECK
        (
            status IN
            (
                'wachtlijst',
                'betaling_in_afwachting',
                'bevestigd',
                'geannuleerd'
            )
        ),

    CONSTRAINT FK_Aanmelding_Persoon
        FOREIGN KEY (persoonId)
        REFERENCES dbo.Persoon (persoonId)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT FK_Aanmelding_Activiteit
        FOREIGN KEY (activiteitId)
        REFERENCES dbo.Activiteit (activiteitId)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT FK_Aanmelding_DeelnameVorm
        FOREIGN KEY (deelnamevormId)
        REFERENCES dbo.DeelnameVorm (deelnamevormId)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT CK_Aanmelding_Reservering
        CHECK
        (
            status <> 'betaling_in_afwachting'
            OR reserveringVervaltOp IS NOT NULL
        )
);
GO

-- 8 Betaling

CREATE TABLE dbo.Betaling
(
    betalingId VARCHAR(10) NOT NULL,
    aanmeldingId VARCHAR(10) NOT NULL,
    betaalstatus VARCHAR(30) NOT NULL
        CONSTRAINT DF_Betaling_Betaalstatus
        DEFAULT 'in_behandeling',

    CONSTRAINT PK_Betaling
        PRIMARY KEY (betalingId),

    CONSTRAINT UQ_Betaling_Aanmelding
        UNIQUE (aanmeldingId),

    CONSTRAINT FK_Betaling_Aanmelding
        FOREIGN KEY (aanmeldingId)
        REFERENCES dbo.Aanmelding (aanmeldingId)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    CONSTRAINT CK_Betaling_Status
        CHECK
        (
            betaalstatus IN
            (
                'in_behandeling',
                'betaald',
                'mislukt',
                'terugbetaald'
            )
        )
);
GO

-- 9 Gefilterde unieke index

CREATE UNIQUE INDEX UX_Aanmelding_EenActievePoging
ON dbo.Aanmelding (persoonId, activiteitId)
WHERE status IN
(
    'wachtlijst',
    'betaling_in_afwachting',
    'bevestigd'
);
GO

-- 10 Trigger-> publiceren vereist minimaal een moment

CREATE TRIGGER dbo.TR_Activiteit_PublicatieMoment
ON dbo.Activiteit
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE i.publicatieStatus = 'gepubliceerd'
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.ActiviteitMoment AS m
              WHERE m.activiteitId = i.activiteitId
          )
    )
    BEGIN
        ;THROW 50001,
            'Een gepubliceerde activiteit moet minimaal een gepland moment hebben.',
            1;
    END;
END;
GO

-- 11 Trigger behoud minimaal eenn publicatiemoment

CREATE TRIGGER dbo.TR_ActiviteitMoment_BehoudPublicatie
ON dbo.ActiviteitMoment
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF EXISTS (
        SELECT 1
        FROM deleted AS d
        INNER JOIN dbo.Activiteit AS a
            ON a.activiteitId = d.activiteitId
        WHERE a.publicatieStatus = 'gepubliceerd'
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.ActiviteitMoment AS m
              WHERE m.activiteitId = a.activiteitId
          )
    )
    BEGIN
        ;THROW 50002,
            'Een gepubliceerde activiteit mag haar laatste geplande moment niet verliezen.',
            1;
    END;
END;
GO

-- ContactKanaal uit het 3NF model van Opdracht 3

CREATE TABLE dbo.ContactKanaal (
    contactkanaalId VARCHAR(10) NOT NULL PRIMARY KEY,
    soort NVARCHAR(40) NOT NULL,
    waarde NVARCHAR(150) NOT NULL,
    persoonId VARCHAR(10) NOT NULL
        REFERENCES dbo.Persoon(persoonId),

    CONSTRAINT UQ_ContactKanaal UNIQUE (
        persoonId,
        soort,
        waarde
    )
);

GO
