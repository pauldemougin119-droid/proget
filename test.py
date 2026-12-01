import sqlite3

conn = sqlite3.connect('game_db.db')
cursor = conn.cursor()

difficulty_id = 1          # id dans la table difficultie (1 à 5)
monster_name = 'Goblin'    # attention : 'Goblin' et pas 'Gobelin' dans ta base

cursor.execute("""
    SELECT DISTINCT Vague.id, Enemy.name, Enemy.hp, Enemy.attack, Enemy.defense
    FROM Vague
    JOIN Vague_enemy
      ON Vague.id = Vague_enemy.id_vague
    JOIN Enemy
      ON Vague_enemy.id_enemy = Enemy.name
    JOIN Vague_difficultie
      ON Vague.id = Vague_difficultie.id_vague
    WHERE Vague_difficultie.id_difficultie = ?
      AND Enemy.name = ?
""", (difficulty_id, monster_name))

monsters = cursor.fetchall()

for vague_id, nom, hp, attaque, defense in monsters:
    print(f"Vague {vague_id}  Nom: {nom}, PV: {hp}, Attaque: {attaque}, Défense: {defense}")

conn.close()