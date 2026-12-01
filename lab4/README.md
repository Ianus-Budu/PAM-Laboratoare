# Laboratorul 4 — Fitness App (varianta 3)

Extinde laboratorul 3 cu cereri GET prin HTTPS, serializare JSON și Clean Architecture. Interfața și navigarea folosesc aceleași ecrane, carduri și temă. Căutarea, filtrarea, sortarea și favoritele continuă să funcționeze local peste datele feed-ului.

## Contractul API

| Variantă | Feed | Detalii |
|---|---|---|
| V1 | GemStore, categorii și produse | Un produs Sportwear Set |
| V2 | Sănătate, servicii și medici | O programare |
| V3 | Fitness, provocare, planuri și antrenamente | Sala Mid City Gym Training |
| V4 | Învățare, cursuri și plan de studiu | Un curs React cu lecții |

Serverul este `https://test-api-jlbn.onrender.com`. Aplicația folosește `/lab2026/v3/feed` și `/lab2026/v3/feed/details`. Răspunsul de detalii V3 conține o singură sală, disponibilă fără parametri. La selectarea unui program, ID-ul său din feed identifică programul în interfață, iar cererea de detalii furnizează sala asociată afișată la „Available at”. Deschiderea sălii din acel ecran reutilizează rezultatul deja primit. „Start Now” dintr-un plan deschide sala și încarcă detaliile direct.

## Fluxul datelor

1. **Presentation** — `HomeCubit` cere feed-ul la pornire și trimite starea către ecrane. `GymDetailsLoader` gestionează încărcarea detaliilor pe ruta deschisă. Eroarea oferă butonul „Try again”.
2. **Domain** — `LoadFitnessFeed` și `LoadGymDetails` folosesc interfața `FitnessRepository` și returnează entități Dart independente de Flutter și HTTP.
3. **Data** — `RemoteFitnessRepository` apelează `FitnessRemoteSource`. `JsonHttpClient` verifică răspunsul HTTP, aplică un timeout și decodează UTF-8/JSON. DTO-urile `FitnessFeedDto` și `GymDetailsDto` oferă `fromJson`, `toJson` și maparea în entități.

Dependența directă adăugată este `http: ^1.6.0`. Serializarea este implementată în Dart, fără generare de cod. Fișierul JSON local este folosit exclusiv ca fixture pentru teste.

## Rulare

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```
