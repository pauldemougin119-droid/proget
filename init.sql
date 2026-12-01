CREATE TABLE IF NOT EXISTS "Character" (
	"id" INTEGER NOT NULL,
	"name" TEXT,
	"hp" INTEGER,
	"attack" INTEGER,
	"defense" INTEGER,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "Enemy" (
	"name" TEXT,
	"hp" INTEGER,
	"attack" INTEGER,
	"defense" INTEGER,
	FOREIGN KEY ("name") REFERENCES "Vague_enemy"("id_enemy")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("name") REFERENCES "save_enemy"("id_enemy")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("name") REFERENCES "dropable"("id_enemy")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "Item" (
	"name" TEXT,
	"rarity_id" INTEGER,
	"item_type" TEXT,
	FOREIGN KEY ("name") REFERENCES "item_effet"("id_item")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("name") REFERENCES "team_save"("id_team")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "Vague" (
	"id" INTEGER NOT NULL,
	"start" INTEGER,
	"end" INTEGER,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id") REFERENCES "Vague_enemy"("id_vague")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("id") REFERENCES "Vague_difficultie"("id_vague")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "Effet" (
	"id" INTEGER NOT NULL,
	"hp" INTEGER,
	"attack" INTEGER,
	"defense" INTEGER,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id") REFERENCES "item_effet"("id_effet")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "item_effet" (
	"id" INTEGER NOT NULL,
	"id_effet" INTEGER,
	"id_item" TEXT,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "Vague_enemy" (
	"id" INTEGER NOT NULL,
	"id_vague" INTEGER,
	"id_enemy" TEXT,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "rarity" (
	"id" INTEGER NOT NULL,
	"name" TEXT,
	"drop_rate" NUMERIC,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id") REFERENCES "Item"("rarity_id")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "dropable" (
	"id" INTEGER NOT NULL,
	"id_item" TEXT,
	"id_enemy" TEXT,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_item") REFERENCES "Item"("name")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "dificultie" (
	"id" INTEGER NOT NULL,
	"lap" INTEGER,
	"health_multiplier" NUMERIC,
	"attack_multiplier" NUMERIC,
	"defense_multiplier" NUMERIC,
	"item_multiplier" NUMERIC,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "save" (
	"id" INTEGER NOT NULL,
	"player_name" TEXT,
	"score" INTEGER,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id") REFERENCES "inventory"("id_save")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("id") REFERENCES "team_save"("id_save")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "save_enemy" (
	"id" INTEGER NOT NULL,
	"id_save" INTEGER,
	"id_enemy" TEXT,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_save") REFERENCES "save"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "inventory" (
	"id" INTEGER NOT NULL,
	"id_item" TEXT,
	"id_save" INTEGER,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_item") REFERENCES "Item"("name")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "team" (
	"id" INTEGER NOT NULL,
	"id_charatere_actuelle" INTEGER,
	"id_item" INTEGER,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id") REFERENCES "team_save"("id_team")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "character_actuelle" (
	"id" INTEGER NOT NULL,
	"name" TEXT,
	"pv" INTEGER,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id") REFERENCES "team"("id_charatere_actuelle")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "team_save" (
	"id" INTEGER NOT NULL,
	"id_save" INTEGER,
	"id_team" TEXT,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "Vague_difficultie" (
	"id" INTEGER NOT NULL,
	"id_vague" INTEGER,
	"id_difficultie" INTEGER,
	PRIMARY KEY("id"),
	FOREIGN KEY ("id_difficultie") REFERENCES "dificultie"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);


-- ========== PERSONNAGES ==========
INSERT INTO "Character" ("id", "name", "hp", "attack", "defense") VALUES
(1, 'Guerrier', 120, 25, 20),
(2, 'Mage',      80, 40, 8),
(3, 'Archer',    90, 30, 12),
(4, 'Voleur',    85, 35, 10),
(5, 'Paladin',  140, 20, 30);

-- ========== DIFFICULTE ==========
INSERT INTO "dificultie" ("id", "lap", "health_multiplier", "attack_multiplier", "defense_multiplier", "item_multiplier") VALUES
(1, 1, 1.0, 1.0, 1.0, 1.0),
(2, 2, 1.3, 1.2, 1.2, 1.1),
(3, 3, 1.6, 1.5, 1.4, 1.2),
(4, 4, 2.0, 1.8, 1.7, 1.4),
(5, 5, 2.5, 2.2, 2.0, 1.6);

-- ========== RARETE ==========
INSERT INTO "rarity" ("id", "name", "drop_rate") VALUES
(1, 'Commun',      0.60),
(2, 'Peu commun',  0.25),
(3, 'Rare',        0.10),
(4, 'Epique',      0.04),
(5, 'Legendaire',  0.01);

-- ========== EFFETS ==========
INSERT INTO "Effet" ("id", "hp", "attack", "defense") VALUES
(1, 30,  0,  0),
(2,  0, 10,  0),
(3,  0,  0, 10),
(4,  5, 15,  0),
(5, 10,  0, 15),
(6,  0,  5,  5),
(7,  0, 25,  0),
(8, 50, 20, 20);

-- ========== ITEMS ==========
INSERT INTO "Item" ("name", "rarity", "item_type") VALUES
('Potion de soin',     'Commun',     'consommable'),
('Epee en fer',        'Commun',     'arme'),
('Bouclier en bois',   'Commun',     'armure'),
('Amulette de force',  'Peu commun', 'accessoire'),
('Armure en cuir',     'Peu commun', 'armure'),
('Anneau de vitesse',  'Rare',       'accessoire'),
('Epee enflammee',     'Epique',     'arme'),
('Couronne du roi',    'Legendaire', 'accessoire');

-- ========== ITEM <-> EFFET ==========
INSERT INTO "item_effet" ("id", "id_effet", "id_item") VALUES
(1, 1, 'Potion de soin'),
(2, 2, 'Epee en fer'),
(3, 3, 'Bouclier en bois'),
(4, 4, 'Amulette de force'),
(5, 5, 'Armure en cuir'),
(6, 6, 'Anneau de vitesse'),
(7, 7, 'Epee enflammee'),
(8, 8, 'Couronne du roi');

-- ========== VAGUES ==========
INSERT INTO "Vague" ("id", "start", "end") VALUES
(1,  1,  5),
(2,  6, 10),
(3, 11, 15),
(4, 16, 20),
(5, 21, 25);

-- ========== VAGUE <-> ENNEMI ==========
INSERT INTO "Vague_enemy" ("id", "id_vague", "id_enemy") VALUES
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

-- ========== SAUVEGARDES ==========
INSERT INTO "save" ("id", "player_name", "score") VALUES
(1, 'Alice',   1250),
(2, 'Bob',      830),
(3, 'Charlie', 4200);

-- ========== SAUVEGARDE <-> ENNEMI ==========
INSERT INTO "save_enemy" ("id", "id_save", "id_enemy") VALUES
(1, 1, 'Goblin'),
(2, 1, 'Slime'),
(3, 2, 'Loup'),
(4, 3, 'Troll'),
(5, 3, 'Dragon');

-- ========== DROPS ==========
INSERT INTO "dropable" ("id", "id_item", "id_enemy") VALUES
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

-- ========== INVENTAIRE ==========
INSERT INTO "inventory" ("id", "id_item", "id_save") VALUES
(1, 'Potion de soin',    1),
(2, 'Epee en fer',       1),
(3, 'Bouclier en bois',  2),
(4, 'Potion de soin',    2),
(5, 'Epee enflammee',    3),
(6, 'Couronne du roi',   3),
(7, 'Amulette de force', 3);

-- ========== PERSONNAGES ACTUELS (en partie) ==========
INSERT INTO "character_actuelle" ("id", "name", "pv") VALUES
(1, 'Guerrier', 120),
(2, 'Mage',      65),
(3, 'Archer',    90),
(4, 'Paladin',  110),
(5, 'Voleur',    40);

-- ========== EQUIPES ==========
INSERT INTO "team" ("id", "id_charatere_actuelle", "id_item") VALUES
(1, 1, 2),
(2, 2, 4),
(3, 3, 1),
(4, 4, 3),
(5, 5, 6);

-- ========== EQUIPE <-> SAUVEGARDE ==========
INSERT INTO "team_save" ("id", "id_save", "id_team") VALUES
(1, 1, '1'),
(2, 1, '2'),
(3, 2, '3'),
(4, 3, '4'),
(5, 3, '5');

-- ========== ENNEMIS (en dernier à cause des cles etrangeres) ==========
INSERT INTO "Enemy" ("name", "hp", "attack", "defense") VALUES
('Goblin',         10,  20,  30),
('Slime',          15,   8,   5),
('Loup',           25,  18,  10),
('Chauve-souris',  12,  14,   6),
('Squelette',      30,  22,  15),
('Orc',            60,  30,  20),
('Troll',         100,  40,  35),
('Dragon',        250,  70,  50);


INSERT INTO "Vague_difficultie" ("id", "id_vague", "id_difficultie") VALUES
(1, 1, 1),
(2, 1, 2),
(3, 2, 1),
(4, 2, 3),
(5, 3, 2),
(6, 3, 4),
(7, 4, 1),
(8, 4, 5),
(9, 5, 3),
(10, 5, 4),
(11, 6, 2),
(12, 6, 5),
(13, 7, 1),
(14, 7, 3),
(15, 8, 4),
(16, 8, 5),
(17, 9, 2),
(18, 9, 3),
(19, 10, 1),
(20, 10, 5);
