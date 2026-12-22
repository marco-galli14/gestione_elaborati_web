CREATE DATABASE IF NOT EXISTS gestione_elaborati_web
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE gestione_elaborati_web;

-- 1. Gruppi (proposte in formazione oppure gruppi già formati)
CREATE TABLE IF NOT EXISTS gruppi (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    capogruppo_id INT UNSIGNED NOT NULL,
    max_componenti INT UNSIGNED NOT NULL,
    stato ENUM('proposta', 'formato') NOT NULL DEFAULT 'proposta',
    creato_il TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_gruppi_max_componenti
        CHECK (max_componenti >= 1)
) ENGINE=InnoDB;

-- 2. Utenti (studenti e amministratori: professori/tutor)
CREATE TABLE IF NOT EXISTS utenti (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_gruppo INT UNSIGNED NULL,
    nome VARCHAR(100) NOT NULL,
    cognome VARCHAR(100) NOT NULL,
    email VARCHAR(190) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    ruolo ENUM('studente', 'amministratore') NOT NULL DEFAULT 'studente',
    creato_il TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_utenti_gruppo
        FOREIGN KEY (id_gruppo) REFERENCES gruppi(id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Aggiunta vincolo FK capogruppo_id dopo la creazione di utenti (riferimento circolare)
ALTER TABLE gruppi
    ADD CONSTRAINT fk_gruppi_capogruppo
        FOREIGN KEY (capogruppo_id) REFERENCES utenti(id)
        ON DELETE RESTRICT ON UPDATE CASCADE;

-- 3. Richieste di partecipazione (vincolo di richiesta unica gestito lato applicativo/PHP)
CREATE TABLE IF NOT EXISTS richieste_gruppo (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    gruppo_id INT UNSIGNED NOT NULL,
    utente_id INT UNSIGNED NOT NULL,
    stato ENUM('in_attesa', 'accettata', 'rifiutata') NOT NULL DEFAULT 'in_attesa',
    creata_il TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_richieste_gruppo
        FOREIGN KEY (gruppo_id) REFERENCES gruppi(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_richieste_utente
        FOREIGN KEY (utente_id) REFERENCES utenti(id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 4. Proposte di progetto (senza titolo; al massimo una per gruppo; se rifiutata resta bloccata)
CREATE TABLE IF NOT EXISTS proposte_progetto (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    gruppo_id INT UNSIGNED NOT NULL,
    autore_id INT UNSIGNED NOT NULL,
    descrizione TEXT NOT NULL,
    stato ENUM('in_valutazione', 'approvata', 'rifiutata') NOT NULL DEFAULT 'in_valutazione',
    creata_il TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_proposte_gruppo
        FOREIGN KEY (gruppo_id) REFERENCES gruppi(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_proposte_autore
        FOREIGN KEY (autore_id) REFERENCES utenti(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    UNIQUE KEY uq_proposta_per_gruppo (gruppo_id)
) ENGINE=InnoDB;

-- 5. Notifiche (per studenti e amministratori)
CREATE TABLE IF NOT EXISTS notifiche (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    utente_id INT UNSIGNED NOT NULL,
    descrizione VARCHAR(255) NOT NULL,
    creata_il TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notifiche_utente
        FOREIGN KEY (utente_id) REFERENCES utenti(id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;
