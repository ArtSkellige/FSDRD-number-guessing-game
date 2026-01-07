CREATE TABLE users (user_id SERIAL PRIMARY KEY, username VARCHAR(22) NOT NULL UNIQUE, games_played INT, best_game INT);
