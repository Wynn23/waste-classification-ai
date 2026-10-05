-- ==========================================================
-- SKEMA DATABASE LENGKAP WASTE CLASSIFICATION (SQLite)
-- Database File: backend/predictions.db
-- ==========================================================

-- 1. Tabel Pengguna (Users)
CREATE TABLE IF NOT EXISTS users (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,
    username         VARCHAR(50)  NOT NULL UNIQUE,
    email            VARCHAR(120) NOT NULL UNIQUE,
    hashed_password  VARCHAR(255) NOT NULL,
    full_name        VARCHAR(100),
    created_at       DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);
CREATE INDEX IF NOT EXISTS idx_users_email    ON users(email);

-- 2. Tabel Riwayat Klasifikasi Sampah (Prediction History)
CREATE TABLE IF NOT EXISTS prediction_history (
    id                   INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id              INTEGER,
    filename             VARCHAR(255) NOT NULL,
    predicted_class      VARCHAR(50)  NOT NULL,
    confidence           FLOAT        NOT NULL,
    all_predictions_json TEXT,
    created_at           DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_history_user_id      ON prediction_history(user_id);
CREATE INDEX IF NOT EXISTS idx_history_created_at   ON prediction_history(created_at);
CREATE INDEX IF NOT EXISTS idx_history_class        ON prediction_history(predicted_class);

-- 3. Profil Rewards per User (poin, streak, badge)
CREATE TABLE IF NOT EXISTS reward_profiles (
    user_id            INTEGER PRIMARY KEY,
    points             INTEGER NOT NULL DEFAULT 0,
    total_earned       INTEGER NOT NULL DEFAULT 0,
    total_scans        INTEGER NOT NULL DEFAULT 0,
    class_counts_json  TEXT NOT NULL DEFAULT '{}',
    streak             INTEGER NOT NULL DEFAULT 0,
    last_scan_date     VARCHAR(10),
    last_daily_claim   VARCHAR(10),
    badges_json        TEXT NOT NULL DEFAULT '[]',
    updated_at         DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 4. Riwayat Poin (history transaksi poin)
CREATE TABLE IF NOT EXISTS point_history (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id     INTEGER NOT NULL,
    amount      INTEGER NOT NULL,
    reason      VARCHAR(255) NOT NULL,
    type        VARCHAR(20) NOT NULL DEFAULT 'scan',
    meta_json   TEXT,
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_point_history_user_id ON point_history(user_id);
CREATE INDEX IF NOT EXISTS idx_point_history_created  ON point_history(created_at);

-- 5. Penukaran Hadiah (redeem)
CREATE TABLE IF NOT EXISTS redemptions (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id     INTEGER NOT NULL,
    reward_id   VARCHAR(50) NOT NULL,
    title       VARCHAR(120) NOT NULL,
    cost        INTEGER NOT NULL,
    code        VARCHAR(20) NOT NULL,
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_redemptions_user_id ON redemptions(user_id);
