# Database Assignments

Database-opdrachten voor SE3 rond de casus **Campus EventDesk**: activiteiten publiceren, deelnemers registreren en aanmeldingen en betalingen verwerken.

Alles draait op Microsoft SQL Server 2022 in Docker.

## Wat heb je nodig

- Docker Desktop
- Git
- Optioneel: DBeaver of een andere SQL-client

## Projectstructuur

```
Database/
├── docker-compose.yml
├── .env.example
└── sql/
    ├── Opdracht 2/
    ├── Opdracht 3/
    ├── Opdracht 4/
    ├── Opdracht 5/
    └── Opdracht 6/
```

Elke opdracht heeft een eigen database:

- `CampusEventDesk_Opdracht2`
- `CampusEventDesk_Opdracht3`
- `CampusEventDesk_Opdracht4`
- `CampusEventDesk_Opdracht5`
- `CampusEventDesk_Opdracht6`

## Opstarten

Maak een `.env` aan op basis van het voorbeeld en vul je eigen wachtwoord in bij `MSSQL_SA_PASSWORD`:

```bash
cp .env.example .env
```

Het `.env`-bestand staat in `.gitignore`. Zet nooit een wachtwoord in de repository.

Start de SQL Server-container:

```bash
docker compose up -d
docker ps
```

De container heet `eventdesk-sql` en luistert op poort `1433`. De data blijft bewaard in het volume `eventdesk-sql-data`.

## Scripts uitvoeren

Met DBeaver maak je verbinding met `localhost`, poort `1433`, gebruiker `sa` en het wachtwoord uit `.env`.

Via de terminal gebruik je `sqlcmd` in de container. Laad eerst de `.env`:

```bash
set -a; . ./.env; set +a
```

Voer daarna een script uit:

```bash
docker exec -i -e SQLCMDPASSWORD="$MSSQL_SA_PASSWORD" eventdesk-sql \
  /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -I -b \
  < "sql/Opdracht 5/01_create_tables_eventdesk_opdracht5.sql"
```

- `-C` vertrouwt het servercertificaat.
- `-I` zet `QUOTED_IDENTIFIER` aan.
- `-b` stopt bij een fout.

## Uitvoeringsvolgorde

Voer per opdracht de bestanden uit in numerieke volgorde. Doe dit vanuit een lege server. Bestaat de database al, dan stopt bestand `01` met een fout.

Opdracht 2, 3 en 4 voer je in deze volgorde uit. `04_controle_queries.sql` van Opdracht 3 vergelijkt met de database van Opdracht 2, dus die moet eerst bestaan.

### Opdracht 5

Voer `01` t/m `05` uit en daarna `07` voor de uitgangssituatie.

`06_transactie.sql` test je twee keer:

1. Zet `@betalingId` tijdelijk op `'B008'` en voer het bestand uit. Je krijgt fout 2627 en de transactie wordt teruggedraaid.
2. Zet `@betalingId` terug op `'B012'` en voer het opnieuw uit. Je krijgt `Transactie geslaagd`.

Voer na elke uitvoering `07` uit om het resultaat te controleren.

### Opdracht 6

Opdracht 6 gebruikt dezelfde basis als Opdracht 5, maar in `CampusEventDesk_Opdracht6`. Maak die database aan door `01` en `02` van Opdracht 5 uit te voeren met de databasenaam vervangen:

```bash
for f in 01_create_tables_eventdesk_opdracht5 02_insert_testdata; do
  sed 's/CampusEventDesk_Opdracht5/CampusEventDesk_Opdracht6/g' "sql/Opdracht 5/$f.sql" |
  docker exec -i -e SQLCMDPASSWORD="$MSSQL_SA_PASSWORD" eventdesk-sql \
    /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -I -b
done
```

Voer daarna `00` t/m `05` van Opdracht 6 uit. `00_voorbereiding.sql` vult de aanvullende testdata aan die Opdracht 6 nodig heeft.

`04_tests.sql` bevat tests die bewust een fout geven (test 2 en test 4). Voer dit bestand uit in DBeaver, zodat je alle vier de tests in één keer ziet.

Via `sqlcmd` lukt dat niet: na de fout in test 2 meldt de ODBC-client `Invalid cursor state` en slaat hij de rest van het bestand over. Dat ligt aan de client, niet aan de SQL. Wil je toch de terminal gebruiken, voer de tests dan per blok uit.
