import sqlite3

connection = sqlite3.connect("datasets/pokemon.sqlite3")
connection.close()