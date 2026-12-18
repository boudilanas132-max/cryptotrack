-- CryptoTrack MySQL Schema (reference & manual initialization)
-- Note: Spring Boot JPA (ddl-auto: update) also creates/updates tables automatically.

CREATE DATABASE IF NOT EXISTS cryptotrack_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE cryptotrack_db;

CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(180) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'USER',
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    avatar_url VARCHAR(500) NULL,
    preferred_currency VARCHAR(10) NOT NULL DEFAULT 'USD',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS cryptocurrencies (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    coingecko_id VARCHAR(100) NOT NULL UNIQUE,
    symbol VARCHAR(20) NOT NULL,
    name VARCHAR(120) NOT NULL,
    image_url VARCHAR(500) NULL,
    current_price DECIMAL(24, 8) NOT NULL DEFAULT 0,
    price_change_percentage_24h DECIMAL(10, 4) NULL DEFAULT 0,
    market_cap DECIMAL(28, 2) NULL DEFAULT 0,
    total_volume DECIMAL(28, 2) NULL DEFAULT 0,
    high_24h DECIMAL(24, 8) NULL DEFAULT 0,
    low_24h DECIMAL(24, 8) NULL DEFAULT 0,
    market_cap_rank INT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    last_updated TIMESTAMP NULL
);

CREATE TABLE IF NOT EXISTS favorites (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    crypto_id BIGINT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_user_crypto_fav UNIQUE (user_id, crypto_id),
    CONSTRAINT fk_fav_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_fav_crypto FOREIGN KEY (crypto_id) REFERENCES cryptocurrencies(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS portfolios (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    name VARCHAR(120) NOT NULL,
    description VARCHAR(500) NULL,
    cash_balance DECIMAL(20, 4) NOT NULL DEFAULT 10000.0000,
    initial_balance DECIMAL(20, 4) NOT NULL DEFAULT 10000.0000,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_portfolio_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS portfolio_holdings (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    portfolio_id BIGINT NOT NULL,
    crypto_id BIGINT NOT NULL,
    quantity DECIMAL(28, 10) NOT NULL DEFAULT 0,
    average_buy_price DECIMAL(24, 8) NOT NULL DEFAULT 0,
    CONSTRAINT uk_portfolio_crypto UNIQUE (portfolio_id, crypto_id),
    CONSTRAINT fk_holding_portfolio FOREIGN KEY (portfolio_id) REFERENCES portfolios(id) ON DELETE CASCADE,
    CONSTRAINT fk_holding_crypto FOREIGN KEY (crypto_id) REFERENCES cryptocurrencies(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS transactions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    portfolio_id BIGINT NOT NULL,
    crypto_id BIGINT NOT NULL,
    type VARCHAR(10) NOT NULL, -- BUY or SELL
    quantity DECIMAL(28, 10) NOT NULL,
    unit_price DECIMAL(24, 8) NOT NULL,
    total_amount DECIMAL(20, 4) NOT NULL,
    executed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    note VARCHAR(255) NULL,
    CONSTRAINT fk_tx_portfolio FOREIGN KEY (portfolio_id) REFERENCES portfolios(id) ON DELETE CASCADE,
    CONSTRAINT fk_tx_crypto FOREIGN KEY (crypto_id) REFERENCES cryptocurrencies(id) ON DELETE CASCADE
);
