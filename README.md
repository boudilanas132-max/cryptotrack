# CryptoTrack

**Application mobile de suivi des cryptomonnaies et des investissements virtuels en temps réel**  
Réalisée par **Boudil Anas** et **Et-thami Rania**  
Technologies : **Flutter (Dart) · Spring Boot (Java 17) · MySQL · CoinGecko API · JWT · Swagger/OpenAPI**

---

## Structure du projet

- `backend/` — API REST Spring Boot 3 (Spring Security + JWT, JPA/Hibernate, CoinGecko sync, Swagger/OpenAPI, tests d'intégration)
- `mobile/` — Application mobile Flutter (Marché, graphiques `fl_chart`, favoris, portefeuille virtuel, simulation BUY/SELL, historique, profil, console Admin)
- `docs/` — [ARCHITECTURE.md](docs/ARCHITECTURE.md), [schema.sql](docs/schema.sql), [CryptoTrack.postman_collection.json](docs/CryptoTrack.postman_collection.json)
- `docker-compose.yml` — Base de données MySQL 8 prête à l'emploi

---

## Prérequis & Démarrage rapide

### 1. Base de données MySQL
- **Option A (Docker) :**
  ```bash
  docker compose up -d
  ```
- **Option B (XAMPP / MySQL local sur port 3306) :**  
  Démarrez MySQL dans XAMPP (`root` sans mot de passe par défaut). La base `cryptotrack_db` est créée automatiquement par Spring Boot (`createDatabaseIfNotExist=true`), ou manuellement via `docs/schema.sql`.

### 2. Backend Spring Boot (`backend/`)
```bash
cd backend
mvn spring-boot:run
```
- API disponible sur : `http://localhost:8080`
- Documentation interactive **Swagger UI** : `http://localhost:8080/swagger-ui.html`
- Variables d'environnement optionnelles : `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET`, `COINGECKO_API_KEY`.

**Comptes initialisés automatiquement :**
- **Utilisateur démo :** `user@cryptotrack.com` / `User123!` (Portefeuille Principal de `$10,000`)
- **Administrateur :** `admin@cryptotrack.com` / `Admin123!`

### 3. Application Mobile Flutter (`mobile/`)
```bash
cd mobile
flutter pub get
flutter run
```
- Sur **émulateur Android**, l'application pointe par défaut sur `http://10.0.2.2:8080`.
- Sur **Web / Desktop**, elle pointe sur `http://localhost:8080`.
- L'URL du serveur est également modifiable directement dans l'écran de connexion (icône serveur en haut à droite) ou dans **Profil → Serveur API Backend**.

---

## Tests automatisés

### Backend (JUnit 5 + MockMvc + H2)
```bash
cd backend
mvn test
```

### Mobile Flutter (Analyze + Widget/Unit Tests)
```bash
cd mobile
flutter analyze
flutter test
```

---

## Couverture du Cahier des Charges (BF01 – BF13)

| Réf | Fonctionnalité | Implémentation |
| --- | --- | --- |
| BF01 | Inscription | `POST /api/auth/register` + `RegisterScreen` (création auto du portefeuille initial) |
| BF02 | Connexion | `POST /api/auth/login` + `LoginScreen` (JWT Bearer) |
| BF03 | Gestion des profils | `GET/PUT /api/users/me`, `PUT /api/users/me/password` + `ProfileScreen` |
| BF04 | Liste des cryptos | `GET /api/cryptos` + `MarketScreen` avec recherche |
| BF05 | Prix en temps réel | `CoinGeckoService` (`@Scheduled`) + actualisation périodique Flutter |
| BF06 | Détails crypto | `GET /api/cryptos/{id}` & `/chart` + `CryptoDetailScreen` (`fl_chart`) |
| BF07 | Favoris | `/api/favorites/**` + `FavoritesScreen` |
| BF08 | Portefeuille virtuel | `/api/portfolios/**` + `PortfolioScreen` (création, sélection, réinitialisation) |
| BF09 | Achat simulé | `POST /api/portfolios/{id}/transactions` (`BUY`) + `TradeBottomSheet` |
| BF10 | Vente simulée | `POST /api/portfolios/{id}/transactions` (`SELL`) + `TradeBottomSheet` |
| BF11 | Historique | `GET /api/transactions` + `TransactionsScreen` (filtres ALL/BUY/SELL) |
| BF12 | Statistiques | `GET /api/portfolios/{id}/stats` + graphique de répartition & P&L |
| BF13 | Administration | `/api/admin/**` + `AdminScreen` (stats, utilisateurs, catalogue cryptos) |
