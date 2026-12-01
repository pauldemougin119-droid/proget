```mermaid
erDiagram
	Effet ||--o{ item_effet : references
	Vague ||--o{ Vague_enemy : references
	save_enemy }o--|| save : references
	save ||--o{ inventory : references
	team ||--o{ team_save : references
	save ||--o{ team_save : references
	character_actuelle ||--o{ team : references
	Enemy ||--|| Vague_enemy : references
	Enemy ||--|| save_enemy : references
	Enemy ||--|| dropable : references
	dropable ||--|| Item : references
	inventory ||--|| Item : references
	Item ||--|| item_effet : references
	Item ||--|| team_save : references
	rarity ||--o{ Item : references
	Vague ||--o{ Vague_difficultie : references
	Vague_difficultie }o--|| dificultie : references

	Character {
		INTEGER id
		TEXT(65535) name
		INTEGER hp
		INTEGER attack
		INTEGER defense
	}

	Enemy {
		TEXT(65535) name
		INTEGER hp
		INTEGER attack
		INTEGER defense
	}

	Item {
		TEXT(65535) name
		INTEGER rarity_id
		TEXT(65535) item_type
	}

	Vague {
		INTEGER id
		INTEGER start
		INTEGER end
	}

	Effet {
		INTEGER id
		INTEGER hp
		INTEGER attack
		INTEGER defense
	}

	item_effet {
		INTEGER id
		INTEGER id_effet
		TEXT(65535) id_item
	}

	Vague_enemy {
		INTEGER id
		INTEGER id_vague
		TEXT(65535) id_enemy
	}

	rarity {
		INTEGER id
		TEXT(65535) name
		NUMERIC drop_rate
	}

	dropable {
		INTEGER id
		TEXT(65535) id_item
		TEXT(65535) id_enemy
	}

	dificultie {
		INTEGER id
		INTEGER lap
		NUMERIC health_multiplier
		NUMERIC attack_multiplier
		NUMERIC defense_multiplier
		NUMERIC item_multiplier
	}

	save {
		INTEGER id
		TEXT(65535) player_name
		INTEGER score
	}

	save_enemy {
		INTEGER id
		INTEGER id_save
		TEXT(65535) id_enemy
	}

	inventory {
		INTEGER id
		TEXT(65535) id_item
		INTEGER id_save
	}

	team {
		INTEGER id
		INTEGER id_charatere_actuelle
		INTEGER id_item
	}

	character_actuelle {
		INTEGER id
		TEXT(65535) name
		INTEGER pv
	}

	team_save {
		INTEGER id
		INTEGER id_save
		TEXT(65535) id_team
	}

	Vague_difficultie {
		INTEGER id
		INTEGER id_vague
		INTEGER id_difficultie
	}