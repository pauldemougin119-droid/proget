PRAGMA foreign_keys = OFF;

-- ========== RESET (supprime les anciennes tables, donc plus de doublons) ==========
DROP TABLE IF EXISTS "team_save";
DROP TABLE IF EXISTS "team";
DROP TABLE IF EXISTS "character_actuelle";
DROP TABLE IF EXISTS "inventory";
DROP TABLE IF EXISTS "save_enemy";
DROP TABLE IF EXISTS "save";
DROP TABLE IF EXISTS "dropable";
DROP TABLE IF EXISTS "Vague_difficultie";
DROP TABLE IF EXISTS "Vague_enemy";
DROP TABLE IF EXISTS "item_effet";
DROP TABLE IF EXISTS "Effet";
DROP TABLE IF EXISTS "Item";
DROP TABLE IF EXISTS "rarity";
DROP TABLE IF EXISTS "Enemy";
DROP TABLE IF EXISTS "Vague";
DROP TABLE IF EXISTS "Character";
DROP TABLE IF EXISTS "dificultie";   -- ancienne table avec la faute de frappe
DROP TABLE IF EXISTS "difficultie";

-- ========== TABLES ==========
CREATE TABLE "Character" (
	"id" INTEGER NOT NULL,
	"name" TEXT,
	"hp" INTEGER,
	"attack" INTEGER,
	"defense" INTEGER,
	PRIMARY KEY("id")
);

CREATE TABLE "Enemy" (
	"name" TEXT NOT NULL,
	"hp" INTEGER,
	"attack" INTEGER,
	"defense" INTEGER,
	PRIMARY KEY("name")
);

CREATE TABLE "rarity" (
	"id" INTEGER NOT NULL,
	"name" TEXT,
	"drop_rate" NUMERIC,
	PRIMARY KEY("id")
);

CREATE TABLE "Item" (
	"name" TEXT NOT NULL,
	"rarity_id" INTEGER,
	"item_type" TEXT,
	PRIMARY KEY("name"),
	FOREIGN KEY ("rarity_id") REFERENCES "rarity"("id")
);

CREATE TABLE "Effet" (
	"id" INTEGER NOT NULL,
	"hp" INTEGER,
	"attack" INTEGER,
	"defense" INTEGER,
	PRIMARY KEY("id")
);

CREATE TABLE "item_effet" (
	"id" INTEGER NOT NULL,
	"id_effet" INTEGER,
	"id_item" TEXT,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_effet") REFERENCES "Effet"("id"),
	FOREIGN KEY ("id_item") REFERENCES "Item"("name")
);

CREATE TABLE "Vague" (
	"id" INTEGER NOT NULL,
	"start" INTEGER,
	"end" INTEGER,
	PRIMARY KEY("id")
);

CREATE TABLE "Vague_enemy" (
	"id" INTEGER NOT NULL,
	"id_vague" INTEGER,
	"id_enemy" TEXT,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_vague") REFERENCES "Vague"("id"),
	FOREIGN KEY ("id_enemy") REFERENCES "Enemy"("name")
);

CREATE TABLE "difficultie" (
	"id" INTEGER NOT NULL,
	"lap" INTEGER,
	"health_multiplier" NUMERIC,
	"attack_multiplier" NUMERIC,
	"defense_multiplier" NUMERIC,
	"item_multiplier" NUMERIC,
	PRIMARY KEY("id")
);

CREATE TABLE "Vague_difficultie" (
	"id" INTEGER NOT NULL,
	"id_vague" INTEGER,
	"id_difficultie" INTEGER,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_vague") REFERENCES "Vague"("id"),
	FOREIGN KEY ("id_difficultie") REFERENCES "difficultie"("id")
);

CREATE TABLE "dropable" (
	"id" INTEGER NOT NULL,
	"id_item" TEXT,
	"id_enemy" TEXT,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_item") REFERENCES "Item"("name"),
	FOREIGN KEY ("id_enemy") REFERENCES "Enemy"("name")
);

CREATE TABLE "save" (
	"id" INTEGER NOT NULL,
	"player_name" TEXT,
	"score" INTEGER,
	PRIMARY KEY("id")
);

CREATE TABLE "save_enemy" (
	"id" INTEGER NOT NULL,
	"id_save" INTEGER,
	"id_enemy" TEXT,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_save") REFERENCES "save"("id"),
	FOREIGN KEY ("id_enemy") REFERENCES "Enemy"("name")
);

CREATE TABLE "inventory" (
	"id" INTEGER NOT NULL,
	"id_item" TEXT,
	"id_save" INTEGER,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_item") REFERENCES "Item"("name"),
	FOREIGN KEY ("id_save") REFERENCES "save"("id")
);

CREATE TABLE "character_actuelle" (
	"id" INTEGER NOT NULL,
	"name" TEXT,
	"pv" INTEGER,
	PRIMARY KEY("id")
);

CREATE TABLE "team" (
	"id" INTEGER NOT NULL,
	"id_charatere_actuelle" INTEGER,
	"id_item" TEXT,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_charatere_actuelle") REFERENCES "character_actuelle"("id"),
	FOREIGN KEY ("id_item") REFERENCES "Item"("name")
);

CREATE TABLE "team_save" (
	"id" INTEGER NOT NULL,
	"id_save" INTEGER,
	"id_team" INTEGER,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_save") REFERENCES "save"("id"),
	FOREIGN KEY ("id_team") REFERENCES "team"("id")
);

-- ========== DONNEES (INSERT OR REPLACE : remplace si l'id existe deja) ==========
INSERT OR REPLACE INTO "Character" ("id", "name", "hp", "attack", "defense") VALUES
(1, 'Guerrier', 120, 25, 20),
(2, 'Mage',      80, 40, 8),
(3, 'Archer',    90, 30, 12),
(4, 'Voleur',    85, 35, 10),
(5, 'Paladin',  140, 20, 30);

INSERT OR REPLACE INTO "difficultie" ("id", "lap", "health_multiplier", "attack_multiplier", "defense_multiplier", "item_multiplier") VALUES
(1, 1, 1.0, 1.0, 1.0, 1.0),
(2, 2, 1.3, 1.2, 1.2, 1.1),
(3, 3, 1.6, 1.5, 1.4, 1.2),
(4, 4, 2.0, 1.8, 1.7, 1.4),
(5, 5, 2.5, 2.2, 2.0, 1.6);

INSERT OR REPLACE INTO "rarity" ("id", "name", "drop_rate") VALUES
(1, 'Commun',      0.60),
(2, 'Peu commun',  0.25),
(3, 'Rare',        0.10),
(4, 'Epique',      0.04),
(5, 'Legendaire',  0.01);

INSERT OR REPLACE INTO "Effet" ("id", "hp", "attack", "defense") VALUES
(1, 30,  0,  0),
(2,  0, 10,  0),
(3,  0,  0, 10),
(4,  5, 15,  0),
(5, 10,  0, 15),
(6,  0,  5,  5),
(7,  0, 25,  0),
(8, 50, 20, 20);

INSERT OR REPLACE INTO "Item" ("name", "rarity_id", "item_type") VALUES
('Potion de soin',     1, 'consommable'),
('Epee en fer',        1, 'arme'),
('Bouclier en bois',   1, 'armure'),
('Amulette de force',  2, 'accessoire'),
('Armure en cuir',     2, 'armure'),
('Anneau de vitesse',  3, 'accessoire'),
('Epee enflammee',     4, 'arme'),
('Couronne du roi',    5, 'accessoire');

INSERT OR REPLACE INTO "item_effet" ("id", "id_effet", "id_item") VALUES
(1, 1, 'Potion de soin'),
(2, 2, 'Epee en fer'),
(3, 3, 'Bouclier en bois'),
(4, 4, 'Amulette de force'),
(5, 5, 'Armure en cuir'),
(6, 6, 'Anneau de vitesse'),
(7, 7, 'Epee enflammee'),
(8, 8, 'Couronne du roi');

INSERT OR REPLACE INTO "Vague" ("id", "start", "end") VALUES
(1,  1,  5),
(2,  6, 10),
(3, 11, 15),
(4, 16, 20),
(5, 21, 25);

INSERT OR REPLACE INTO "Enemy" ("name", "hp", "attack", "defense") VALUES
('Goblin',         10,  20,  30),
('Slime',          15,   8,   5),
('Loup',           25,  18,  10),
('Chauve-souris',  12,  14,   6),
('Squelette',      30,  22,  15),
('Orc',            60,  30,  20),
('Troll',         100,  40,  35),
('Dragon',        250,  70,  50);

INSERT OR REPLACE INTO "Vague_enemy" ("id", "id_vague", "id_enemy") VALUES
(1,  1, 'Goblin'),
(2,  1, 'Slime'),
(3,  2, 'Goblin'),
(4,  2, 'Loup'),
(5,  2, 'Chauve-souris'),
(6,  3, 'Squelette'),
(7,  3, 'Orc'),
(8,  4, 'Orc'),
(9,  4, 'Troll'),
(10, 5, 'Troll'),
(11, 5, 'Dragon');

-- Seules les vagues 1 a 5 existent dans la table Vague
INSERT OR REPLACE INTO "Vague_difficultie" ("id", "id_vague", "id_difficultie") VALUES
(1, 1, 1),
(2, 1, 2),
(3, 2, 1),
(4, 2, 3),
(5, 3, 2),
(6, 3, 4),
(7, 4, 1),
(8, 4, 5),
(9, 5, 3),
(10, 5, 4);

INSERT OR REPLACE INTO "save" ("id", "player_name", "score") VALUES
(1, 'Alice',   1250),
(2, 'Bob',      830),
(3, 'Charlie', 4200);

INSERT OR REPLACE INTO "save_enemy" ("id", "id_save", "id_enemy") VALUES
(1, 1, 'Goblin'),
(2, 1, 'Slime'),
(3, 2, 'Loup'),
(4, 3, 'Troll'),
(5, 3, 'Dragon');

INSERT OR REPLACE INTO "dropable" ("id", "id_item", "id_enemy") VALUES
(1,  'Potion de soin',    'Goblin'),
(2,  'Potion de soin',    'Slime'),
(3,  'Epee en fer',       'Goblin'),
(4,  'Bouclier en bois',  'Squelette'),
(5,  'Amulette de force', 'Orc'),
(6,  'Armure en cuir',    'Loup'),
(7,  'Anneau de vitesse', 'Chauve-souris'),
(8,  'Epee enflammee',    'Troll'),
(9,  'Couronne du roi',   'Dragon'),
(10, 'Potion de soin',    'Orc');

INSERT OR REPLACE INTO "inventory" ("id", "id_item", "id_save") VALUES
(1, 'Potion de soin',    1),
(2, 'Epee en fer',       1),
(3, 'Bouclier en bois',  2),
(4, 'Potion de soin',    2),
(5, 'Epee enflammee',    3),
(6, 'Couronne du roi',   3),
(7, 'Amulette de force', 3);

INSERT OR REPLACE INTO "character_actuelle" ("id", "name", "pv") VALUES
(1, 'Guerrier', 120),
(2, 'Mage',      65),
(3, 'Archer',    90),
(4, 'Paladin',  110),
(5, 'Voleur',    40);

INSERT OR REPLACE INTO "team" ("id", "id_charatere_actuelle", "id_item") VALUES
(1, 1, 'Epee en fer'),
(2, 2, 'Amulette de force'),
(3, 3, 'Potion de soin'),
(4, 4, 'Bouclier en bois'),
(5, 5, 'Anneau de vitesse');

INSERT OR REPLACE INTO "team_save" ("id", "id_save", "id_team") VALUES
(1, 1, 1),
(2, 1, 2),
(3, 2, 3),
(4, 3, 4),
(5, 3, 5);

PRAGMA foreign_keys = ON;