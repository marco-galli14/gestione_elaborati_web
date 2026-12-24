-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Creato il: Dic 24, 2026 alle 12:17
-- Versione del server: 10.4.32-MariaDB
-- Versione PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `gestione_elaborati_web`
--
CREATE DATABASE IF NOT EXISTS gestione_elaborati_web
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE gestione_elaborati_web;

-- --------------------------------------------------------

--
-- Struttura della tabella `gruppi`
--

CREATE TABLE `gruppi` (
  `id` int(10) UNSIGNED NOT NULL,
  `capogruppo_id` int(10) UNSIGNED NOT NULL,
  `max_componenti` int(10) UNSIGNED NOT NULL,
  `stato` enum('proposta','formato') NOT NULL DEFAULT 'proposta'
) ENGINE=InnoDB;

-- --------------------------------------------------------

--
-- Struttura della tabella `notifiche`
--

CREATE TABLE `notifiche` (
  `id` int(10) UNSIGNED NOT NULL,
  `destinatario_id` int(10) UNSIGNED NOT NULL,
  `descrizione` varchar(255) NOT NULL,
  `creata_il` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struttura della tabella `proposte_progetto`
--

CREATE TABLE `proposte_progetto` (
  `id` int(10) UNSIGNED NOT NULL,
  `gruppo_id` int(10) UNSIGNED NOT NULL,
  `autore_id` int(10) UNSIGNED NOT NULL,
  `descrizione` text NOT NULL,
  `stato` enum('in_valutazione','approvata','rifiutata') NOT NULL DEFAULT 'in_valutazione'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struttura della tabella `richieste_gruppo`
--

CREATE TABLE `richieste_gruppo` (
  `id` int(10) UNSIGNED NOT NULL,
  `gruppo_id` int(10) UNSIGNED NOT NULL,
  `utente_id` int(10) UNSIGNED NOT NULL,
  `stato` enum('in_attesa','accettata','rifiutata') NOT NULL DEFAULT 'in_attesa'
  `creata_il` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struttura della tabella `utenti`
--

CREATE TABLE `utenti` (
  `id` int(10) UNSIGNED NOT NULL,
  `id_gruppo` int(10) UNSIGNED DEFAULT NULL,
  `nome` varchar(100) NOT NULL,
  `cognome` varchar(100) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password` varchar(255) NOT NULL,
  `ruolo` enum('studente','amministratore') NOT NULL DEFAULT 'studente'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Indici per le tabelle scaricate
--

--
-- Indici per le tabelle `gruppi`
--
ALTER TABLE `gruppi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_gruppi_capogruppo` (`capogruppo_id`);

--
-- Indici per le tabelle `notifiche`
--
ALTER TABLE `notifiche`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_notifiche_utente` (`destinatario_id`);

--
-- Indici per le tabelle `proposte_progetto`
--
ALTER TABLE `proposte_progetto`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_proposta_per_gruppo` (`gruppo_id`),
  ADD KEY `fk_proposte_autore` (`autore_id`);

--
-- Indici per le tabelle `richieste_gruppo`
--
ALTER TABLE `richieste_gruppo`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_richieste_gruppo` (`gruppo_id`),
  ADD KEY `fk_richieste_utente` (`utente_id`);

--
-- Indici per le tabelle `utenti`
--
ALTER TABLE `utenti`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `fk_utenti_gruppo` (`id_gruppo`);

--
-- AUTO_INCREMENT per le tabelle scaricate
--

--
-- AUTO_INCREMENT per la tabella `gruppi`
--
ALTER TABLE `gruppi`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `notifiche`
--
ALTER TABLE `notifiche`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `proposte_progetto`
--
ALTER TABLE `proposte_progetto`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `richieste_gruppo`
--
ALTER TABLE `richieste_gruppo`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `utenti`
--
ALTER TABLE `utenti`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Limiti per le tabelle scaricate
--

--
-- Limiti per la tabella `gruppi`
--
ALTER TABLE `gruppi`
  ADD CONSTRAINT `fk_gruppi_capogruppo` FOREIGN KEY (`capogruppo_id`) REFERENCES `utenti` (`id`) ON UPDATE CASCADE;

--
-- Limiti per la tabella `notifiche`
--
ALTER TABLE `notifiche`
  ADD CONSTRAINT `fk_notifiche_utente` FOREIGN KEY (`destinatario_id`) REFERENCES `utenti` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Limiti per la tabella `proposte_progetto`
--
ALTER TABLE `proposte_progetto`
  ADD CONSTRAINT `fk_proposte_autore` FOREIGN KEY (`autore_id`) REFERENCES `utenti` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_proposte_gruppo` FOREIGN KEY (`gruppo_id`) REFERENCES `gruppi` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Limiti per la tabella `richieste_gruppo`
--
ALTER TABLE `richieste_gruppo`
  ADD CONSTRAINT `fk_richieste_gruppo` FOREIGN KEY (`gruppo_id`) REFERENCES `gruppi` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_richieste_utente` FOREIGN KEY (`utente_id`) REFERENCES `utenti` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Limiti per la tabella `utenti`
--
ALTER TABLE `utenti`
  ADD CONSTRAINT `fk_utenti_gruppo` FOREIGN KEY (`id_gruppo`) REFERENCES `gruppi` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
