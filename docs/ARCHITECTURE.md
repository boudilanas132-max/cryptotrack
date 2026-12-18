# Architecture Technique — CryptoTrack

**Auteurs :** Boudil Anas & Et-thami Rania  
**Stack :** Flutter (Dart) · Spring Boot (Java 17) · MySQL 8 · CoinGecko API · Spring Security + JWT · Swagger/OpenAPI

---

## 1. Architecture Globale Client-Serveur

```
┌─────────────────────────────────────────────────────────────┐
│                Application Mobile Flutter (Dart)             │
│  Marché · Graphiques fl_chart · Favoris · Portefeuille      │
│  Simulation BUY/SELL · Historique · Profil · Console Admin  │
└──────────────────────────────┬──────────────────────────────┘
                               │ REST / JSON + Bearer JWT
                               ▼
┌─────────────────────────────────────────────────────────────┐
│                  Backend Spring Boot (Java 17)              │
│  SecurityConfig + JwtAuthenticationFilter (Spring Security) │
│  Controllers: Auth, User, Crypto, Favorite, Portfolio, Admin│
│  Services: AuthService, PortfolioService, CoinGeckoService  │
│  OpenAPI / Swagger UI (/swagger-ui.html)                    │
└───────────────┬─────────────────────────────┬───────────────┘
                │ JPA / Hibernate             │ RestClient + @Scheduled
                ▼                             ▼
┌───────────────────────────┐   ┌─────────────────────────────┐
│      MySQL (cryptotrack)  │   │      CoinGecko API v3       │
│  users, cryptocurrencies, │   │  /coins/markets             │
│  favorites, portfolios,   │   │  /coins/{id}/market_chart   │
│  portfolio_holdings,      │   │  (avec cache TTL & fallback)│
│  transactions             │   └─────────────────────────────┘
└───────────────────────────┘
```

## 2. Sécurité & Contrôle d'Accès

- **Mots de passe :** chiffrés avec `BCryptPasswordEncoder`.
- **Authentification :** `POST /api/auth/register` et `POST /api/auth/login` génèrent un JWT signé HS256.
- **Autorisations :**
  - Public : `/api/auth/**`, `/api/health`, `/swagger-ui/**`, `/v3/api-docs/**`, `GET /api/cryptos/**`
  - Authentifié (`USER` / `ADMIN`) : `/api/users/**`, `/api/favorites/**`, `/api/portfolios/**`, `/api/transactions`
  - Administrateur (`ROLE_ADMIN`) : `/api/admin/**`
- **Clé API CoinGecko :** stockée exclusivement côté backend (`COINGECKO_API_KEY`), jamais exposée à l'application mobile.

## 3. Modèle de Données (MySQL)

- `users` : comptes utilisateurs, rôle (`USER`/`ADMIN`), statut `enabled`, devise préférée.
- `cryptocurrencies` : catalogue des cryptomonnaies (`coingecko_id`, prix, variation 24h, market cap, volume, `active`).
- `favorites` : table d'association `(user_id, crypto_id)`.
- `portfolios` : portefeuilles virtuels (`cash_balance`, `initial_balance`).
- `portfolio_holdings` : positions actuelles par crypto (`quantity`, `average_buy_price`).
- `transactions` : journal immuable des opérations simulées (`BUY` / `SELL`, `unit_price`, `total_amount`, `executed_at`).

## 4. Résilience API Externe (CoinGecko)

- Synchronisation planifiée (`@Scheduled`) avec gestion d'erreurs si CoinGecko est indisponible ou limite le débit (rate limit) : les derniers cours stockés en base restent servis sans interruption.
- Cache mémoire TTL pour les graphiques historiques (`/coins/{id}/market_chart`) avec série de repli déterministe en cas de coupure réseau.
