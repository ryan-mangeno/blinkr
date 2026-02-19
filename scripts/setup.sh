#!/usr/bin/env bash

set -e

echo "=== blink Setup Script ==="

echo "[1/6] Updating system packages..."
sudo apt-get update -y >/dev/null 2>&1

echo "[2/6] Installing essential packages..."
sudo apt-get install -y \
    build-essential \
    curl \
    git \
    libsqlite3-dev \
    pkg-config \
    libssl-dev \
    openssh-client \
    openssh-server >/dev/null 2>&1

if ! command -v rustc &> /dev/null; then
    echo "[3/6] Installing Rust toolchain..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y >/dev/null 2>&1
    source $HOME/.cargo/env
else
    echo "[3/6] Rust already installed, skipping..."
fi

DB_DIR="$HOME/blink_db"
if [ ! -d "$DB_DIR" ]; then
    echo "[5/6] Creating blink DB directory..."
    mkdir -p "$DB_DIR"
else
    echo "[5/6] blink DB directory already exists, skipping..."
fi

DB_FILE="$DB_DIR/blink.db"
if [ ! -f "$DB_FILE" ]; then
    echo "[6/6] Initializing SQLite database..."
    sqlite3 "$DB_FILE" <<EOF
CREATE TABLE IF NOT EXISTS tokens (
    id INTEGER PRIMARY KEY,
    token TEXT UNIQUE NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    description TEXT
);

CREATE TABLE IF NOT EXISTS jobs (
    id INTEGER PRIMARY KEY,
    token_id INTEGER NOT NULL,
    script TEXT NOT NULL,
    status TEXT DEFAULT 'pending',
    output TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    finished_at DATETIME,
    FOREIGN KEY(token_id) REFERENCES tokens(id)
);
EOF
else
    echo "[6/6] SQLite DB already exists, skipping..."
fi

echo "blink-fn  setup complete!"
echo "Database path: $DB_FILE"