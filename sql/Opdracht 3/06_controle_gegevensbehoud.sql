-- Controle gegevensbehoud na normalisatie.
-- Vergelijking tussen Opdracht 2 en Opdracht 3.
-- Verwacht: 0 verschillen per vergelijking.
-- Uitvoeren via sqlcmd met parameter -b.

USE CampusEventDesk_Opdracht3;
GO

IF DB_ID(N'CampusEventDesk_Opdracht2') IS NULL
   OR OBJECT_ID(
       N'CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie',
       N'U'
   ) IS NULL
BEGIN
    THROW 51000, N'Originele registratietabel ontbreekt.', 1;
END;
GO

-- Controle 1: Personen en subtypen.
-- Verwacht: beide vergelijkingen leveren 0 records op.

-- O2 naar O3.
SELECT persoonId, persoonNaam, typeDeelnemer,
       studentnummer, medewerkernummer,
       externeOrganisatieNaam
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie
WHERE persoonId IS NOT NULL
EXCEPT
SELECT persoonId, naam, typeDeelnemer,
       studentnummer, medewerkernummer,
       externeOrganisatieNaam
FROM dbo.Persoon;

-- O3 naar O2.
SELECT persoonId, naam, typeDeelnemer,
       studentnummer, medewerkernummer,
       externeOrganisatieNaam
FROM dbo.Persoon
EXCEPT
SELECT persoonId, persoonNaam, typeDeelnemer,
       studentnummer, medewerkernummer,
       externeOrganisatieNaam
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie
WHERE persoonId IS NOT NULL;
GO

-- Controle 2: Activiteiten, locaties en activiteitsvormen.
-- Verwacht: beide vergelijkingen leveren 0 records op.

-- O2 naar O3.
SELECT activiteitId, code, titel, beschrijving,
       capaciteit, publicatieStatus,
       locatieId, aanduiding,
       activiteitsvormId, activiteitsvormNaam,
       vervolgActiviteitId
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie
EXCEPT
SELECT A.activiteitId, A.code, A.titel, A.beschrijving,
       A.capaciteit, A.publicatieStatus,
       L.locatieId, L.aanduiding,
       AV.activiteitsvormId, AV.naam,
       A.vervolgActiviteitId
FROM dbo.Activiteit AS A
INNER JOIN dbo.Locatie AS L
    ON A.locatieId = L.locatieId
INNER JOIN dbo.Activiteitsvorm AS AV
    ON A.activiteitsvormId = AV.activiteitsvormId;

-- O3 naar O2.
SELECT A.activiteitId, A.code, A.titel, A.beschrijving,
       A.capaciteit, A.publicatieStatus,
       L.locatieId, L.aanduiding,
       AV.activiteitsvormId, AV.naam,
       A.vervolgActiviteitId
FROM dbo.Activiteit AS A
INNER JOIN dbo.Locatie AS L
    ON A.locatieId = L.locatieId
INNER JOIN dbo.Activiteitsvorm AS AV
    ON A.activiteitsvormId = AV.activiteitsvormId
EXCEPT
SELECT activiteitId, code, titel, beschrijving,
       capaciteit, publicatieStatus,
       locatieId, aanduiding,
       activiteitsvormId, activiteitsvormNaam,
       vervolgActiviteitId
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie;
GO

-- Controle 3: Deelnamevormen en reserveringstijden.
-- Vergelijking beperkt tot de geselecteerde testset.
-- Verwacht: beide vergelijkingen leveren 0 records op.

-- O2 naar O3.
SELECT aanmeldingId, deelnamevormId,
       deelnamevormNaam, reserveringVervaltOp
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie
WHERE aanmeldingId IS NOT NULL
  AND aanmeldingId NOT IN (
      'AM002', 'AM003', 'AM004', 'AM005',
      'AM007', 'AM009', 'AM010', 'AM016', 'AM017', 'AM018'
  )
EXCEPT
SELECT AM.aanmeldingId, AM.deelnamevormId,
       DV.naam, AM.reserveringVervaltOp
FROM dbo.Aanmelding AS AM
INNER JOIN dbo.DeelnameVorm AS DV
    ON AM.deelnamevormId = DV.deelnamevormId;

-- O3 naar O2.
SELECT AM.aanmeldingId, AM.deelnamevormId,
       DV.naam, AM.reserveringVervaltOp
FROM dbo.Aanmelding AS AM
INNER JOIN dbo.DeelnameVorm AS DV
    ON AM.deelnamevormId = DV.deelnamevormId
EXCEPT
SELECT aanmeldingId, deelnamevormId,
       deelnamevormNaam, reserveringVervaltOp
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie
WHERE aanmeldingId IS NOT NULL
  AND aanmeldingId NOT IN (
      'AM002', 'AM003', 'AM004', 'AM005',
      'AM007', 'AM009', 'AM010', 'AM016', 'AM017', 'AM018'
  );
GO

-- Controle 4: Categorieën en categoriekoppelingen.
-- Verwacht: beide vergelijkingen leveren 0 records op.

-- O2 naar O3.
SELECT R.activiteitId, S.value AS categorie
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.categorieen, ';') AS S
WHERE NOT (
    (R.activiteitId = 'A04' AND S.value LIKE 'C02|%')
    OR (R.activiteitId = 'A06' AND S.value LIKE 'C01|%')
)
EXCEPT
SELECT AC.activiteitId,
       CONCAT(C.categorieId, '|', C.naam)
FROM dbo.ActiviteitCategorie AS AC
INNER JOIN dbo.Categorie AS C
    ON AC.categorieId = C.categorieId;

-- O3 naar O2.
SELECT AC.activiteitId,
       CONCAT(C.categorieId, '|', C.naam)
FROM dbo.ActiviteitCategorie AS AC
INNER JOIN dbo.Categorie AS C
    ON AC.categorieId = C.categorieId
EXCEPT
SELECT R.activiteitId, S.value AS categorie
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.categorieen, ';') AS S
WHERE NOT (
    (R.activiteitId = 'A04' AND S.value LIKE 'C02|%')
    OR (R.activiteitId = 'A06' AND S.value LIKE 'C01|%')
);
GO

-- Controle 5: Tags en tagkoppelingen.
-- Verwacht: beide vergelijkingen leveren 0 records op.

-- O2 naar O3.
SELECT R.activiteitId, S.value AS tag
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.tags, ';') AS S
WHERE NOT (
    R.activiteitId = 'A04' AND S.value LIKE 'T02|%'
)
EXCEPT
SELECT AT.activiteitId,
       CONCAT(T.tagId, '|', T.trefwoord)
FROM dbo.ActiviteitTag AS AT
INNER JOIN dbo.Tag AS T
    ON AT.tagId = T.tagId;

-- O3 naar O2.
SELECT AT.activiteitId,
       CONCAT(T.tagId, '|', T.trefwoord)
FROM dbo.ActiviteitTag AS AT
INNER JOIN dbo.Tag AS T
    ON AT.tagId = T.tagId
EXCEPT
SELECT R.activiteitId, S.value AS tag
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.tags, ';') AS S
WHERE NOT (
    R.activiteitId = 'A04' AND S.value LIKE 'T02|%'
);
GO

-- Controle 6: Publicerende organisaties.
-- Verwacht: beide vergelijkingen leveren 0 records op.

-- O2 naar O3.
SELECT R.activiteitId, S.value AS organisatie
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.publicerendeOrganisaties, ';') AS S
EXCEPT
SELECT AP.activiteitId,
       CONCAT(O.organisatieId, '|', O.naam, '|', O.soortOrganisatie)
FROM dbo.ActiviteitPublicatie AS AP
INNER JOIN dbo.Organisatie AS O
    ON AP.organisatieId = O.organisatieId;

-- O3 naar O2.
SELECT AP.activiteitId,
       CONCAT(O.organisatieId, '|', O.naam, '|', O.soortOrganisatie)
FROM dbo.ActiviteitPublicatie AS AP
INNER JOIN dbo.Organisatie AS O
    ON AP.organisatieId = O.organisatieId
EXCEPT
SELECT R.activiteitId, S.value AS organisatie
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.publicerendeOrganisaties, ';') AS S;
GO

-- Controle 7: Organiserende organisaties.
-- Verwacht: beide vergelijkingen leveren 0 records op.

-- O2 naar O3.
SELECT R.activiteitId, S.value AS organisatie
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.organiserendeOrganisaties, ';') AS S
WHERE NOT (
    R.activiteitId = 'A01' AND S.value LIKE 'O02|%'
)
EXCEPT
SELECT AO.activiteitId,
       CONCAT(O.organisatieId, '|', O.naam, '|', O.soortOrganisatie)
FROM dbo.ActiviteitOrganisatie AS AO
INNER JOIN dbo.Organisatie AS O
    ON AO.organisatieId = O.organisatieId;

-- O3 naar O2.
SELECT AO.activiteitId,
       CONCAT(O.organisatieId, '|', O.naam, '|', O.soortOrganisatie)
FROM dbo.ActiviteitOrganisatie AS AO
INNER JOIN dbo.Organisatie AS O
    ON AO.organisatieId = O.organisatieId
EXCEPT
SELECT R.activiteitId, S.value AS organisatie
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.organiserendeOrganisaties, ';') AS S
WHERE NOT (
    R.activiteitId = 'A01' AND S.value LIKE 'O02|%'
);
GO

-- Controle 8: Contactkanalen.
-- Verwacht: beide vergelijkingen leveren 0 records op.

-- O2 naar O3.
SELECT R.persoonId, S.value AS contactkanaal
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.contactkanalen, ';') AS S
WHERE S.value NOT LIKE 'CK05|%'
  AND S.value NOT LIKE 'CK07|%'
EXCEPT
SELECT CK.persoonId,
       CONCAT(CK.contactkanaalId, '|', CK.soort, '|', CK.waarde)
FROM dbo.ContactKanaal AS CK;

-- O3 naar O2.
SELECT CK.persoonId,
       CONCAT(CK.contactkanaalId, '|', CK.soort, '|', CK.waarde)
FROM dbo.ContactKanaal AS CK
EXCEPT
SELECT R.persoonId, S.value AS contactkanaal
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.contactkanalen, ';') AS S
WHERE S.value NOT LIKE 'CK05|%'
  AND S.value NOT LIKE 'CK07|%';
GO

-- Controle 9: Activiteitsmomenten.
-- Verwacht: beide vergelijkingen leveren 0 records op.

-- O2 naar O3.
SELECT R.activiteitId, S.value AS moment
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.geplandeMomenten, ';') AS S
WHERE S.value NOT LIKE 'M05|%'
EXCEPT
SELECT M.activiteitId,
       CONCAT(
           M.momentId, '|',
           CONVERT(VARCHAR(19), M.startDatumTijd, 126), '|',
           CONVERT(VARCHAR(19), M.eindDatumTijd, 126)
       )
FROM dbo.ActiviteitMoment AS M;

-- O3 naar O2.
SELECT M.activiteitId,
       CONCAT(
           M.momentId, '|',
           CONVERT(VARCHAR(19), M.startDatumTijd, 126), '|',
           CONVERT(VARCHAR(19), M.eindDatumTijd, 126)
       )
FROM dbo.ActiviteitMoment AS M
EXCEPT
SELECT R.activiteitId, S.value AS moment
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie AS R
CROSS APPLY STRING_SPLIT(R.geplandeMomenten, ';') AS S
WHERE S.value NOT LIKE 'M05|%';
GO

-- Controle 10: Voorwaardekoppelingen.
-- Verwacht: beide vergelijkingen leveren 0 records op.

-- O2 naar O3.
SELECT activiteitId, voorwaardeActiviteitId
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie
WHERE voorwaardeActiviteitId IS NOT NULL
EXCEPT
SELECT activiteitId, voorwaardeActiviteitId
FROM dbo.ActiviteitVoorwaarde;

-- O3 naar O2.
SELECT activiteitId, voorwaardeActiviteitId
FROM dbo.ActiviteitVoorwaarde
EXCEPT
SELECT activiteitId, voorwaardeActiviteitId
FROM CampusEventDesk_Opdracht2.dbo.EventDeskRegistratie
WHERE voorwaardeActiviteitId IS NOT NULL;
GO
