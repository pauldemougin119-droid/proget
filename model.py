"""Couche d'accès aux données MongoDB (DTO + requêtes).

Les classes de ce fichier représentent les documents stockés en base.
Les classes de jeu (game_classes.py) sont construites à partir de ces DTO.
"""
from dataclasses import dataclass
from typing import Dict, List, Any, Optional, TYPE_CHECKING

if TYPE_CHECKING:
    from game_classes import Enemy, Equipable, Consumable

import sqlite3

connexion = sqlite3.connect("game_db.db")
cursor = connexion.cursor()


@dataclass
class CharacterDB:
    name: str
    hp: int
    defense: int
    attack: int

    def __dict__(self):
        return {
            "name": self.name,
            "hp": self.hp,
            "defense": self.defense,
            "attack": self.attack
        }

    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> "CharacterDB":
        return cls(
            name=data["name"],
            hp=data["hp"],
            defense=data["defense"],
            attack=data["attack"]
        )

    @classmethod
    def find_by_name(cls,cursor, name: str) -> Optional["CharacterDB"]:
        # result = db["characters"].find_one({"name": name})
        # return cls.from_dict(result) if result else None
        cursor.execute("SELECT * FROM Character WHERE name = ?", (name,))
        result = cursor.fetchone()
    
        return cls.from_dict(result) if result else None

    @classmethod
    def find_all(cls, cursor) -> List["CharacterDB"]:
        cursor.execute("SELECT * FROM Character")
        results = cursor.fetchall()
        return [cls.from_dict(result) for result in results]


@dataclass
class MonsterDB:
    name: str
    hp: int
    defense: int
    attack: int
    dropable: List["Item"]

    def __dict__(self):
        return {
            "name": self.name,
            "hp": self.hp,
            "defense": self.defense,
            "attack": self.attack,
            "dropable": [item.name for item in self.dropable]
        }

    @classmethod
    def from_dict(cls, db, data: Dict) -> "MonsterDB":
        return cls(
            name=data["name"],
            hp=data["hp"],
            defense=data["defense"],
            attack=data["attack"],
            dropable=[Item.get_from_name(db, item_name)
                      for item_name in data.get("dropable", [])]
        )

    @classmethod
    def find_all(cls, db) -> List["MonsterDB"]:
        cursor.execute("SELECT * FROM monsters")
        results = cursor.fetchall()
        return [cls.from_dict(db, result) for result in results]

    @classmethod
    def find_by_name(cls,db, cursor, name: str) -> Optional["MonsterDB"]:
        cursor.execute("SELECT * FROM monsters WHERE name = ?", (name,))
        result = cursor.fetchone()
        return cls.from_dict(db, result) if result else None

    def to_enemy(self, db, difficulty: "Difficulty") -> "Enemy":
        """Construit un ennemi de jeu avec les multiplicateurs du lap appliqués."""
        from game_classes import Enemy

        hp = int(self.hp * difficulty.health_multiplier)
        return Enemy(
            name=self.name,
            hp=hp,
            max_hp=hp,
            attack=int(self.attack * difficulty.attack_multiplier),
            defense=int(self.defense * difficulty.defense_multiplier),
            dropables=[item.to_game_item(db, difficulty.item_multiplier)
                       for item in self.dropable]
        )
        

@dataclass
class ScoreDB:
    player_name: str
    score: int

    def __dict__(self):
        return {
            "player_name": self.player_name,
            "score": self.score
        }

    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> "ScoreDB":
        return cls(player_name=data["player_name"], score=data["score"])

    @classmethod
    def get_leaderboard(cls,cursor, limit: int = 10) -> List["ScoreDB"]:
        #results = db["scores"].find().sort("score", -1).limit(limit)
        cursor.execute("""SELECT player_name, score FROM save
                       ORDER BY id DESC LIMIT ?""", (limit,))
        results = cursor.fetchall()
       

        return [cls.from_dict({"player_name": row[0], "score": row[1]}) for row in results]

    # def save(self,cursor) -> None:
    #     # db["scores"].insert_one(self.__dict__())
    #     cursor.execute("""INSERT INTO save 
    #                    (player_name, score) VALUES (?, ?)""",
    #                    (self.player_name, self.score))
    #     cursor.fetchall()

        


@dataclass
class CharacterSaveDB:
    name: str
    hp: int
    equipement: List["Item"]

    def __dict__(self):
        return {
            "name": self.name,
            "hp": self.hp,
            "equipement": [item.name for item in self.equipement]
        }

    @classmethod
    def from_dict(cls, db, data: Dict[str, Any]) -> "CharacterSaveDB":
        return cls(
            name=data["name"],
            hp=data["hp"],
            equipement=[Item.get_from_name(db, item_name)
                        for item_name in data.get("equipement", [])]
        )


@dataclass
class MonsterSaveDB:
    name: str
    hp: int

    def __dict__(self):
        return {
            "name": self.name,
            "hp": self.hp
        }

    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> "MonsterSaveDB":
        return cls(name=data["name"], hp=data["hp"])


@dataclass
class SaveDB:
    player_name: str
    score: int
    equipe: List[CharacterSaveDB]
    monsters: List[MonsterSaveDB]
    inventaire: List["Item"]
    vague_actuelle: int = 1

    def __dict__(self):
        return {
            "player_name": self.player_name,
            "score": self.score,
            "vague_actuelle": self.vague_actuelle,
            "equipe": [char.__dict__() for char in self.equipe],
            "monsters": [mon.__dict__() for mon in self.monsters],
            "inventaire": [item.name for item in self.inventaire]
        }

    @classmethod
    def from_dict(cls, db, data: Dict[str, Any]) -> "SaveDB":
        return cls(
            player_name=data["player_name"],
            score=data.get("score", 0),
            vague_actuelle=data.get("vague_actuelle", 1),
            equipe=[CharacterSaveDB.from_dict(db, char)
                    for char in data.get("equipe", [])],
            monsters=[MonsterSaveDB.from_dict(mon)
                      for mon in data.get("monsters", [])],
            inventaire=[Item.get_from_name(db, item_name)
                        for item_name in data.get("inventaire", [])]
        )

    @classmethod
    def find_all(cls,cursor) -> List["SaveDB"]:
        cursor.execute("SELECT * FROM save")
        results = cursor.fetchall()
        return [cls.from_dict( result) for result in results]

    @classmethod
    def find_by_player(cls, db, cursor, player_name: str) -> Optional["SaveDB"]:
        #result = db["saves"].find_one({"player_name": player_name})
        cursor.execute("SELECT * FROM save WHERE player_name = ?", (player_name,))
        result = cursor.fetchone()
        return cls.from_dict(db, result) if result else None

    def save(self, cls, cursor) -> None:
        # Une seule sauvegarde par joueur : on écrase l'ancienne
        # db["saves"].replace_one(
        #     {"player_name": self.player_name},
        #     self.__dict__(),
        #     upsert=True
        # )
        cursor.execute("""
            INSERT OR REPLACE INTO save 
            JOIN team_save on save.id = team_save.save_id
            JOIN save_enemy on save.id = save_enemy.save_id
            JOIN inventory on save.id = inventory.save_id
            (player_name, score, vague_actuelle, equipe, monsters, inventaire)
            VALUES (?, ?, ?, ?, ?, ?)""", (
            self.player_name,
            self.score,
            self.vague_actuelle,
            str([char.__dict__() for char in self.equipe]),
            str([mon.__dict__() for mon in self.monsters]),
            str([item.name for item in self.inventaire])
        ))
        save_data = cursor.fetchall()
        cursor.commit()
        if save_data is None:
            raise ValueError(f"save inconnu : ")
        return cls.from_dict(save_data)

    @classmethod
    def delete(cls, cursor, player_name: str) -> None:
        #db["saves"].delete_one({"player_name": player_name})
        cursor.execute("""DELETE FROM save WHERE player_name = ?""", (player_name,))
        delete_data = cursor.fetchall()
        cursor.commit()
        if delete_data is None:
            raise ValueError(f"supresion inconnu : {player_name}")
        return cls.from_dict(delete_data)


@dataclass
class Item:
    name: str
    item_type: str
    rarity: str
    effect: Dict[str, int]
    consumable: bool

    def __dict__(self):
        return {
            "name": self.name,
            "item_type": self.item_type,
            "rarity": self.rarity,
            "effect": self.effect,
            "consumable": self.consumable
        }

    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> "Item":
        return cls(
            name=data["name"],
            item_type=data["item_type"],
            rarity=data["rarity"],
            effect=data["effect"],
            consumable=data["consumable"]
        )

    @classmethod
    def get_drop_rate(cls,cursor, rarity: str) -> float:
        #rarity_record = db["rarities"].find_one({"name": rarity})
        cursor.execute("""SELECT drop_rate FROM rarity
                       WHERE name = ?""", (rarity,))
        rarity_record = cursor.fetchone()
        if rarity_record is None:
            raise ValueError(f"Rareté inconnue : {rarity}")
        return float(rarity_record.get("drop_rate", 0))

    @classmethod
    def get_from_name(cls, cursor, name: str) -> "Item":
        #item_data = db["items"].find_one({"name": name})
        cursor.execute("SELECT * FROM Item WHERE name = ?", (name,))
        item_data = cursor.fetchone()
        if item_data is None:
            raise ValueError(f"Item inconnu : {name}")
        return cls.from_dict(item_data)

    def to_game_item(self, db, item_multiplier: float = 1.0) -> "Equipable | Consumable":
        from game_classes import Consumable, Equipable

        item_class = Consumable if self.consumable else Equipable
        drop_rate = min(1.0, Item.get_drop_rate(
            db, self.rarity) * item_multiplier)
        return item_class(
            name=self.name,
            item_type=self.item_type,
            stats=dict(self.effect),
            drop_rate=drop_rate,
            rarity=self.rarity
        )


@dataclass
class VagueDB:
    start_number: int
    end_number: int
    monsters: List[MonsterDB]

    def __dict__(self):
        return {
            "start_number": self.start_number,
            "end_number": self.end_number,
            "monsters": [mon.__dict__() for mon in self.monsters]
        }

    @classmethod
    def find_wave_number(cls, db, vague_actuelle: int) -> int:
        """Ramène le numéro de vague dans [1, max_wave] (les vagues bouclent à chaque lap)."""
        max_wave = cls._get_max_wave(db)
        return (vague_actuelle - 1) % max_wave + 1

    @classmethod
    def get_lap(cls, db, vague_actuelle: int) -> int:
        return (vague_actuelle - 1) // cls._get_max_wave(db) + 1

    @classmethod
    def get_wave(cls, cursor, vague_bornee: int) -> Dict[str, Any]:
        # wave = db["vagues"].find_one({"start_number": {"$lte": vague_bornee},
        #                               "end_number": {"$gte": vague_bornee}})
        cursor.execute("""
            SELECT * FROM Vague
            WHERE start <= ?
            AND end >= ?
        """, (vague_bornee, vague_bornee))
        wave = cursor.fetchone()
        if wave is None:
            raise ValueError(f"Aucune vague trouvée pour le numéro {vague_bornee}")
        return wave

    @classmethod
    def get_enemies(cls, db, vague_bornee: int, lap: int) -> List["Enemy"]:
        wave = cls.get_wave(db, vague_bornee)
        difficulty = Difficulty.get_difficulty(db, lap)
        possible_monsters = [MonsterDB.from_dict(db, mon)
                             for mon in wave.get("monsters", [])]
        return [mon.to_enemy(db, difficulty) for mon in possible_monsters]

    @classmethod
    def _get_max_wave(cls, cursor) -> int:
        #max_wave_record = db["vagues"].find_one(sort=[("end_number", -1)])
        cursor.execute("SELECT MAX(end) FROM Vague")
        max_wave_record = cursor.fetchone()
        if max_wave_record is None:
            raise ValueError(
                "Impossible de déterminer le nombre maximum de vagues")
        return max_wave_record.get("end", 1)


@dataclass
class Difficulty:
    lap: int
    health_multiplier: float
    attack_multiplier: float
    defense_multiplier: float
    item_multiplier: float

    def __dict__(self):
        return {
            "lap": self.lap,
            "health_multiplier": self.health_multiplier,
            "attack_multiplier": self.attack_multiplier,
            "defense_multiplier": self.defense_multiplier,
            "item_multiplier": self.item_multiplier
        }

    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> "Difficulty":
        return cls(
            lap=data["lap"],
            health_multiplier=data["health_multiplier"],
            attack_multiplier=data["attack_multiplier"],
            defense_multiplier=data["defense_multiplier"],
            item_multiplier=data["item_multiplier"]
        )

    @classmethod
    def get_difficulty(cls, cursor, lap: int) -> "Difficulty":
        cursor.execute("SELECT * FROM dificultie WHERE lap = ?", (lap,))
        diff_record = cursor.fetchone()
        if diff_record is None:
            # Au-delà du dernier lap défini, on garde la difficulté maximale
            cursor.execute("SELECT * FROM dificultie ORDER BY lap DESC LIMIT 1")
            diff_record = cursor.fetchone()
        if diff_record is None:
            raise ValueError(
                f"Impossible de trouver la difficulté pour le LAP {lap}")
        return cls.from_dict(diff_record)


@dataclass
class Rarity:
    name: str
    drop_rate: float

    def __dict__(self):
        return {
            "name": self.name,
            "drop_rate": self.drop_rate
        }