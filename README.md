# Database Assignments

SQL opdrachten voor SE3 rond de casus Campus EventDesk: activiteiten publiceren, deelnemers registreren en aanmeldingen en betalingen verwerken. Alles draait op Microsoft SQL Server 2022 in Docker.

## Nodig

Docker Desktop, Git en een SQL client zoals DBeaver.

## Opstarten

Maak een `.env` op basis van `.env.example` en vul je eigen wachtwoord in bij `MSSQL_SA_PASSWORD`:

```bash
cp .env.example .env
```

Dat bestand staat in `.gitignore`. Zet nooit een wachtwoord in de repo.

Start de container:

```bash
docker compose up -d
```

De container heet `eventdesk-sql` en luistert op poort `1433`. De data staat in het volume `eventdesk-sql-data` en blijft dus bewaard.

## Scripts uitvoeren

In DBeaver verbind je met `localhost`, poort `1433`, gebruiker `sa` en het wachtwoord uit `.env`.

Via de terminal laad je eerst de `.env`:

```bash
set -a; . ./.env; set +a
```

Daarna draai je een script met `sqlcmd` in de container:

```bash
docker exec -i -e SQLCMDPASSWORD="$MSSQL_SA_PASSWORD" eventdesk-sql \
  /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -I -b \
  < "sql/Opdracht 5/01_create_tables_eventdesk_opdracht5.sql"
```

`-C` vertrouwt het servercertificaat, `-I` zet `QUOTED_IDENTIFIER` aan en `-b` stopt bij een fout.

## Volgorde

Elke opdracht staat in `sql/Opdracht N/` en gebruikt een eigen database `CampusEventDesk_OpdrachtN`. Draai de bestanden per opdracht in numerieke volgorde, vanaf een lege server. Bestaat de database al, dan stopt bestand `01` met een fout.

Opdracht 3 vergelijkt in `04_controle_queries.sql` met de database van Opdracht 2, dus draai Opdracht 2 eerst.
