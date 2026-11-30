-- Lab13 - PHP + MySQL: iscrizione a un esame
-- Database di prova (MariaDB 10.4 / MySQL)
-- Import: mariadb -u root -p < database.sql   (oppure phpMyAdmin > Importa)
-- ATTENZIONE: cancella e ricrea il database "esame" ogni volta che lo importi.

DROP DATABASE IF EXISTS esame;
CREATE DATABASE esame CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE esame;

CREATE TABLE iscritti (
    id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
    matricola        CHAR(6)      NOT NULL,
    nome             VARCHAR(50)  NOT NULL,
    cognome          VARCHAR(50)  NOT NULL,
    email            VARCHAR(100) NOT NULL,
    data_iscrizione  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_matricola (matricola)
) ENGINE=InnoDB;

INSERT INTO iscritti (matricola, nome, cognome, email, data_iscrizione) VALUES
('712297', 'Cristian',  'Soare',     'c.soare@studenti.esempio.it',     '2026-11-20 09:15:00'),
('604512', 'Giulia',    'Bianchi',   'g.bianchi@studenti.esempio.it',   '2026-11-20 10:02:31'),
('598731', 'Marco',     'Rossi',     'm.rossi@studenti.esempio.it',     '2026-11-21 08:47:12'),
('623004', 'Sara',      'Esposito',  's.esposito@studenti.esempio.it',  '2026-11-21 14:30:00'),
('611245', 'Luca',      'Ferrari',   'l.ferrari@studenti.esempio.it',   '2026-11-22 11:11:11'),
('587690', 'Chiara',    'Romano',    'c.romano@studenti.esempio.it',    '2026-11-23 16:45:09'),
('630118', 'Andrea',    'Colombo',   'a.colombo@studenti.esempio.it',   '2026-11-24 09:00:42'),
('615873', 'Francesca', 'Ricci',     'f.ricci@studenti.esempio.it',     '2026-11-25 18:22:05'),
('602349', 'Davide',    'Marino',    'd.marino@studenti.esempio.it',    '2026-11-26 07:58:33'),
('619960', 'Elena',     'Greco',     'e.greco@studenti.esempio.it',     '2026-11-27 13:05:17');

-- Utente usato dallo scheletro mostra_iscritti.php ($user = "user", $password = "password").
-- Se preferisci usare root senza password (come XAMPP), puoi ignorare questa parte.
CREATE USER IF NOT EXISTS 'user'@'localhost' IDENTIFIED BY 'password';
CREATE USER IF NOT EXISTS 'user'@'%'         IDENTIFIED BY 'password';
GRANT ALL PRIVILEGES ON esame.* TO 'user'@'localhost';
GRANT ALL PRIVILEGES ON esame.* TO 'user'@'%';
FLUSH PRIVILEGES;
